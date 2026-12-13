import Foundation

/// Editing rules for a workout in progress. Ported from `frontend/utils/exercises.ts`
/// so both apps behave the same way.
nonisolated extension WorkoutSession {
    /// Builds a fresh workout from a routine, copying each exercise's targets.
    /// A new workout from a routine. Each set starts with the weight and reps of the
    /// same set last time, so you only change what you beat.
    static func from(_ template: WorkoutTemplate, startingAt start: Date = .now, history: [WorkoutSession] = []) -> WorkoutSession {
        WorkoutSession(
            date: ISODate.string(from: start),
            name: template.name,
            exercises: template.exercises.map { exercise in
                let target = exercise.target.cleaned
                return LoggedExercise(
                    exerciseId: exercise.exerciseId,
                    name: exercise.name,
                    muscleGroup: exercise.muscleGroup,
                    sets: WorkoutSet.fresh(
                        count: exercise.targetSets,
                        copying: WorkoutHistory.lastSets(for: exercise.exerciseId, in: history)
                    ),
                    target: target.isEmpty ? nil : target
                )
            }
        )
    }

    /// Moves an exercise up (-1) or down (+1). Does nothing at either end.
    mutating func moveExercise(id: LoggedExercise.ID, by delta: Int) {
        guard let index = exercises.firstIndex(where: { $0.id == id }) else { return }
        let destination = index + delta
        guard exercises.indices.contains(destination) else { return }
        exercises.swapAt(index, destination)
    }

    /// Swaps an exercise for another one in this workout only; the routine is untouched.
    /// Keeps the position, the number of sets and the target. The sets start empty.
    mutating func replaceExercise(id: LoggedExercise.ID, with exercise: Exercise, history: [WorkoutSession] = []) {
        guard exercises.contains(where: { $0.exerciseId == exercise.id }) == false,
              let index = exercises.firstIndex(where: { $0.id == id }) else { return }
        exercises[index].exerciseId = exercise.id
        exercises[index].name = exercise.name
        exercises[index].muscleGroup = exercise.muscleGroup
        exercises[index].sets = WorkoutSet.fresh(
            count: exercises[index].sets.count,
            copying: WorkoutHistory.lastSets(for: exercise.id, in: history)
        )
    }

    /// Adds a catalog exercise at the end, unless it is already in the workout.
    mutating func addExercise(_ exercise: Exercise, history: [WorkoutSession] = []) {
        guard exercises.contains(where: { $0.exerciseId == exercise.id }) == false else { return }
        let previous = WorkoutHistory.lastSets(for: exercise.id, in: history)
        exercises.append(LoggedExercise(
            exerciseId: exercise.id,
            name: exercise.name,
            muscleGroup: exercise.muscleGroup,
            sets: WorkoutSet.fresh(count: max(1, previous.count), copying: previous)
        ))
    }

    mutating func removeExercise(id: LoggedExercise.ID) {
        exercises.removeAll { $0.id == id }
    }

    /// Adds a set that starts with the weight and reps of the last one, which is
    /// usually what the lifter wants for the next set.
    mutating func addSet(toExercise id: LoggedExercise.ID) {
        guard let index = exercises.firstIndex(where: { $0.id == id }) else { return }
        let last = exercises[index].sets.last
        exercises[index].sets.append(WorkoutSet(reps: last?.reps ?? 0, weight: last?.weight ?? 0))
    }

    mutating func removeSet(id setID: WorkoutSet.ID, fromExercise id: LoggedExercise.ID) {
        guard let index = exercises.firstIndex(where: { $0.id == id }),
              exercises[index].sets.count > 1 else { return }
        exercises[index].sets.removeAll { $0.id == setID }
    }

    /// Ticks a set and says what happened.
    /// - With reps entered: done. A rest should start.
    /// - With 0 reps: missed (tried, could not do it). Never counted.
    /// - Already done or missed: back to not done.
    @discardableResult
    mutating func toggleSet(id setID: WorkoutSet.ID, inExercise id: LoggedExercise.ID) -> SetToggleResult {
        guard let exerciseIndex = exercises.firstIndex(where: { $0.id == id }),
              let setIndex = exercises[exerciseIndex].sets.firstIndex(where: { $0.id == setID }) else {
            return .unchanged
        }
        var set = exercises[exerciseIndex].sets[setIndex]
        let result: SetToggleResult
        if set.completed || set.isMissed {
            set.completed = false
            set.missed = false
            result = .cleared
        } else if set.reps <= 0 {
            set.completed = false
            set.missed = true
            result = .missed
        } else {
            set.completed = true
            set.missed = false
            result = .completed
        }
        exercises[exerciseIndex].sets[setIndex] = set
        return result
    }

    /// Fills in the duration at the end of a live workout. Paused time does not count.
    func finished(at end: Date = .now, pausedSeconds: TimeInterval = 0) -> WorkoutSession {
        var session = self
        if isEditingPast != true {
            let minutes = Int(((end.timeIntervalSince(startDate) - pausedSeconds) / 60).rounded())
            session.durationMinutes = max(1, minutes)
        }
        session.isEditingPast = nil
        return session
    }

    /// The first exercise that still has a set to do, or the last one when all are done.
    var currentExercise: LoggedExercise? {
        currentExercise(preferring: nil)
    }

    /// The exercise being worked on: the preferred one while it has open sets, else
    /// the next one after it with open sets, else the first one with open sets.
    func currentExercise(preferring id: LoggedExercise.ID?) -> LoggedExercise? {
        let isOpen: (LoggedExercise) -> Bool = { exercise in
            exercise.sets.contains { $0.completed == false && $0.isMissed == false }
        }
        if let id, let index = exercises.firstIndex(where: { $0.id == id }) {
            if isOpen(exercises[index]) { return exercises[index] }
            if let next = exercises[(index + 1)...].first(where: isOpen) { return next }
        }
        return exercises.first(where: isOpen) ?? exercises.last
    }

    var totalSetCount: Int { exercises.reduce(0) { $0 + $1.sets.count } }

    var finishedSetCount: Int {
        exercises.reduce(0) { total, exercise in total + exercise.sets.count { $0.completed || $0.isMissed } }
    }
}
