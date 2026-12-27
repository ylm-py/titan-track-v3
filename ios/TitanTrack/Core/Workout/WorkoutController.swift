import Foundation
import ActivityKit

/// Runs the workout in progress: editing sets, the rest timer, pausing, the Live
/// Activity and the rest-over notification.
@Observable
final class WorkoutController {
    static let defaultRestKey = "defaultRestSeconds"

    private(set) var clock: WorkoutClock?
    /// Goes up each time a rest ends while the app is open, to trigger haptics.
    private(set) var restFinishedCount = 0

    @ObservationIgnored private let store: StateStore
    @ObservationIgnored private var restTask: Task<Void, Never>?
    /// The exercise last touched, so the Live Activity follows the order you train in.
    @ObservationIgnored private var focusedExerciseID: LoggedExercise.ID?
    @ObservationIgnored private static let clockKey = "workoutClock"

    init(store: StateStore) {
        self.store = store
    }

    var activeWorkout: WorkoutSession? { store.state.activeWorkout }

    var defaultRestSeconds: Int {
        let stored = UserDefaults.standard.integer(forKey: Self.defaultRestKey)
        return stored >= 15 ? stored : 90
    }

    // MARK: Starting and ending

    func start(_ template: WorkoutTemplate) {
        begin(WorkoutSession.from(template, history: store.state.history, isDeload: store.state.isDeload(on: .now)))
    }

    func startEmpty() {
        begin(WorkoutSession(name: "Custom Workout"))
    }

    /// Reopens a past workout to fix it. The clock and rest timer stay off.
    func edit(_ session: WorkoutSession) {
        var copy = session
        copy.isEditingPast = true
        store.update { $0.activeWorkout = copy }
    }

    /// Opens a workout that was done on an earlier day, or that was written on paper. It is
    /// saved like an edit, so the clock stays off.
    func logPast(_ template: WorkoutTemplate?, on day: Date) {
        guard activeWorkout == nil else { return }
        let history = store.state.history
        let start = PastWorkout.start(on: day, history: history)
        var session = template.map {
            WorkoutSession.from($0, startingAt: start, history: history, isDeload: store.state.isDeload(on: start))
        } ?? WorkoutSession(date: ISODate.string(from: start), name: "Custom Workout")
        session.durationMinutes = PastWorkout.duration(of: session.name, history: history)
        session.isEditingPast = true
        store.update { $0.activeWorkout = session }
    }

    func finish() async {
        guard let workout = activeWorkout else { return }
        let paused = clock?.totalPaused(at: .now) ?? 0
        let finished = workout.finished(at: .now, pausedSeconds: paused)
        store.update { state in
            if finished.id == workout.id, state.history.contains(where: { $0.id == finished.id }) {
                state.history = state.history.map { $0.id == finished.id ? finished : $0 }
            } else {
                state.history.insert(finished, at: 0)
            }
            if workout.isEditingPast == true {
                // Its date may have changed, and the website shows the stored order.
                state.history = state.history.map { ($0, $0.startDate) }.sorted { $0.1 > $1.1 }.map(\.0)
            }
            state.activeWorkout = nil
        }
        await stop()
        await store.saveNow()
    }

    func discard() async {
        store.update { $0.activeWorkout = nil }
        await stop()
        await store.saveNow()
    }

    // MARK: Editing

    func update(focusing exerciseID: LoggedExercise.ID? = nil, _ change: (inout WorkoutSession) -> Void) {
        if let exerciseID { focusedExerciseID = exerciseID }
        store.update { state in
            guard var workout = state.activeWorkout else { return }
            change(&workout)
            state.activeWorkout = workout
        }
        refreshLiveActivity()
    }

    func toggleSet(_ setID: WorkoutSet.ID, in exercise: LoggedExercise) {
        var result = SetToggleResult.unchanged
        update(focusing: exercise.id) { result = $0.toggleSet(id: setID, inExercise: exercise.id) }
        if result == .completed, activeWorkout?.isEditingPast != true {
            startRest(seconds: exercise.target?.restSeconds ?? defaultRestSeconds)
        }
    }

    // MARK: Rest and pause

    func startRest(seconds: Int) {
        guard var clock = currentClock() else { return }
        clock.startRest(seconds: seconds, at: .now)
        apply(clock)
    }

    func skipRest() {
        guard var clock = currentClock() else { return }
        clock.clearRest()
        apply(clock)
    }

    func addRest(seconds: Int = 15) {
        adjustRest(by: seconds)
    }

    func adjustRest(by seconds: Int) {
        guard var clock = currentClock() else { return }
        clock.adjustRest(by: seconds, at: .now)
        apply(clock)
    }

    /// Saves the workout as a new routine, keeping its exercises, sets and targets.
    func saveAsRoutine(named name: String) {
        guard let workout = activeWorkout, workout.exercises.isEmpty == false else { return }
        let template = WorkoutTemplate.from(workout, named: name)
        store.update { $0.templates.insert(template, at: 0) }
    }

    func togglePause() {
        guard var clock = currentClock() else { return }
        clock.togglePause(at: .now)
        apply(clock)
    }

    /// Runs a button tapped on the Lock Screen or in the Dynamic Island.
    func handle(_ action: WorkoutAction) {
        switch action {
        case .skipRest: skipRest()
        case .togglePause: togglePause()
        case .addRestTime: addRest()
        }
    }

    /// Brings back the clock and Live Activity after the app was closed, or cleans
    /// them up when the workout ended on another device.
    func restore() {
        guard let workout = activeWorkout, workout.isEditingPast != true else {
            if clock != nil || Activity<WorkoutActivityAttributes>.activities.isEmpty == false {
                Task { await stop() }
            }
            return
        }
        if clock?.workoutID != workout.id {
            let saved = Self.loadClock()
            clock = saved?.workoutID == workout.id ? saved : WorkoutClock(workoutID: workout.id)
        }
        if let clock { apply(clock) }
    }

    // MARK: Private

    private func begin(_ session: WorkoutSession) {
        store.update { $0.activeWorkout = session }
        apply(WorkoutClock(workoutID: session.id))
        Task { await NotificationScheduler.requestAuthorization() }
    }

    private func currentClock() -> WorkoutClock? {
        guard let workout = activeWorkout, workout.isEditingPast != true else { return nil }
        return clock?.workoutID == workout.id ? clock : WorkoutClock(workoutID: workout.id)
    }

    private func apply(_ newClock: WorkoutClock) {
        // A rest that ran out while the app was closed is over.
        var next = newClock
        if next.pausedRestRemaining == nil, let ends = next.restEndsAt, ends <= .now {
            next.clearRest()
        }
        clock = next
        Self.saveClock(next)
        scheduleRestEnd(for: next)
        refreshLiveActivity()
    }

    private func scheduleRestEnd(for clock: WorkoutClock) {
        restTask?.cancel()
        NotificationScheduler.cancelRestEnd()
        guard let ends = clock.restEndsAt, clock.isPaused == false else { return }
        let nextUp = activeWorkout?.currentExercise(preferring: focusedExerciseID)?.displayName.plainExerciseName ?? "next set"
        Task { await NotificationScheduler.scheduleRestEnd(at: ends, nextUp: nextUp) }
        restTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(ends.timeIntervalSinceNow))
            guard Task.isCancelled == false else { return }
            self?.restDidEnd()
        }
    }

    private func restDidEnd() {
        guard var clock, clock.restEndsAt != nil else { return }
        clock.clearRest()
        self.clock = clock
        Self.saveClock(clock)
        restFinishedCount += 1
        refreshLiveActivity()
    }

    private func refreshLiveActivity() {
        guard let workout = activeWorkout, workout.isEditingPast != true, let clock else { return }
        let state = Self.activityState(for: workout, clock: clock, now: .now, focusedExerciseID: focusedExerciseID)
        Task { await LiveActivityController.shared.show(workoutName: workout.name, state: state) }
    }

    private func stop() async {
        restTask?.cancel()
        NotificationScheduler.cancelRestEnd()
        clock = nil
        UserDefaults.standard.removeObject(forKey: Self.clockKey)
        focusedExerciseID = nil
        await LiveActivityController.shared.end()
    }

    static func activityState(
        for workout: WorkoutSession,
        clock: WorkoutClock,
        now: Date,
        focusedExerciseID: LoggedExercise.ID? = nil
    ) -> WorkoutActivityAttributes.ContentState {
        let current = workout.currentExercise(preferring: focusedExerciseID)
        var detail = current.map(setText) ?? "Add an exercise"
        if let reps = current?.target?.reps {
            detail += " · \(reps) reps"
        }
        let start = workout.startDate
        return WorkoutActivityAttributes.ContentState(
            exerciseName: current?.displayName.plainExerciseName ?? workout.name,
            detail: detail,
            finishedSets: workout.finishedSetCount,
            totalSets: workout.totalSetCount,
            effectiveStart: start.addingTimeInterval(clock.totalPaused(at: now)),
            pausedElapsed: clock.isPaused ? clock.activeTime(since: start, at: now) : nil,
            restEndsAt: clock.restEndsAt,
            pausedRestRemaining: clock.pausedRestRemaining,
            restTotalSeconds: clock.restTotalSeconds
        )
    }

    /// "Set 2 of 4", or "Warm-up" before the real sets.
    private static func setText(for exercise: LoggedExercise) -> String {
        let next = exercise.nextSet
        if next?.isWarmup == true { return "Warm-up" }
        let sets = exercise.workSets
        let index = sets.firstIndex { $0.id == next?.id } ?? max(0, sets.count - 1)
        return "Set \(index + 1) of \(sets.count)"
    }

    private static func saveClock(_ clock: WorkoutClock) {
        if let data = try? JSONEncoder().encode(clock) {
            UserDefaults.standard.set(data, forKey: clockKey)
        }
    }

    private static func loadClock() -> WorkoutClock? {
        guard let data = UserDefaults.standard.data(forKey: clockKey) else { return nil }
        return try? JSONDecoder().decode(WorkoutClock.self, from: data)
    }
}
