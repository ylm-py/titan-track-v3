import Foundation

/// Editing rules for a workout in progress. Ported from `frontend/utils/exercises.ts`
/// so both apps behave the same way.
nonisolated extension WorkoutSession {
    /// A new workout from a routine, copying each exercise's targets. Each set starts with
    /// the weight and reps of the same set last time, so you only change what you beat.
    /// In a deload week the weights stay and half of the sets go.
    static func from(
        _ template: WorkoutTemplate,
        startingAt start: Date = .now,
        history: [WorkoutSession] = [],
        isDeload: Bool = false
    ) -> WorkoutSession {
        WorkoutSession(
            date: ISODate.string(from: start),
            name: template.name,
            exercises: template.exercises.map { exercise in
                let target = exercise.target.cleaned
                return LoggedExercise(
                    exerciseId: exercise.exerciseId,
                    name: exercise.name,
                    muscleGroup: exercise.muscleGroup,
                    sets: WorkoutSet.starting(
                        count: isDeload ? (exercise.targetSets + 1) / 2 : exercise.targetSets,
                        from: ExerciseHistory(exerciseID: exercise.exerciseId, sessions: history, before: start).last
                    ),
                    target: target.isEmpty ? nil : target,
                    backup: exercise.backup
                )
            },
            deload: isDeload ? true : nil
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
        exercises[index].sets = WorkoutSet.starting(
            count: exercises[index].workSets.count,
            from: ExerciseHistory(exerciseID: exercise.id, sessions: history).last
        )
    }

    /// Swaps in the planned backup, or swaps back. Keeps the number of sets and the target;
    /// the weights are the ones from last time with that exercise.
    mutating func swapWithBackup(id: LoggedExercise.ID, history: [WorkoutSession] = []) {
        guard let index = exercises.firstIndex(where: { $0.id == id }), let backup = exercises[index].backup,
              exercises.contains(where: { $0.exerciseId == backup.exerciseId }) == false else { return }
        let current = exercises[index]
        exercises[index].exerciseId = backup.exerciseId
        exercises[index].name = backup.name
        exercises[index].muscleGroup = backup.muscleGroup
        exercises[index].backup = BackupExercise(exerciseId: current.exerciseId, name: current.displayName, muscleGroup: current.muscleGroup)
        exercises[index].isBackup = current.isBackup == true ? nil : true
        exercises[index].sets = WorkoutSet.starting(
            count: current.workSets.count,
            from: ExerciseHistory(exerciseID: backup.exerciseId, sessions: history).last
        )
    }

    /// Adds a catalog exercise at the end, unless it is already in the workout.
    mutating func addExercise(_ exercise: Exercise, history: [WorkoutSession] = []) {
        guard exercises.contains(where: { $0.exerciseId == exercise.id }) == false else { return }
        let last = ExerciseHistory(exerciseID: exercise.id, sessions: history).last
        exercises.append(LoggedExercise(
            exerciseId: exercise.id,
            name: exercise.name,
            muscleGroup: exercise.muscleGroup,
            sets: WorkoutSet.starting(count: last?.sets.count ?? 1, from: last)
        ))
    }

    mutating func removeExercise(id: LoggedExercise.ID) {
        exercises.removeAll { $0.id == id }
    }

    /// Puts back something that was just deleted. If its place is gone, it goes at the end.
    mutating func restore(_ undo: WorkoutUndo) {
        switch undo {
        case .exercise(let exercise, let index):
            guard exercises.contains(where: { $0.id == exercise.id || $0.exerciseId == exercise.exerciseId }) == false else { return }
            exercises.insert(exercise, at: min(index, exercises.count))
        case .set(let set, let index, let exerciseID):
            guard let exercise = exercises.firstIndex(where: { $0.id == exerciseID }),
                  exercises[exercise].sets.contains(where: { $0.id == set.id }) == false else { return }
            exercises[exercise].sets.insert(set, at: min(index, exercises[exercise].sets.count))
        }
    }

    /// Adds the same set again right below, still to do.
    mutating func copySet(id setID: WorkoutSet.ID, inExercise id: LoggedExercise.ID) {
        guard let exercise = exercises.firstIndex(where: { $0.id == id }),
              let index = exercises[exercise].sets.firstIndex(where: { $0.id == setID }) else { return }
        let set = exercises[exercise].sets[index]
        exercises[exercise].sets.insert(WorkoutSet(reps: set.reps, weight: set.weight, warmup: set.warmup), at: index + 1)
    }

    /// Adds a set that starts with the weight and reps of the last one, which is
    /// usually what the lifter wants for the next set.
    mutating func addSet(toExercise id: LoggedExercise.ID) {
        guard let index = exercises.firstIndex(where: { $0.id == id }) else { return }
        let last = exercises[index].workSets.last
        exercises[index].sets.append(WorkoutSet(reps: last?.reps ?? 0, weight: last?.weight ?? 0))
    }

    /// Adds a warm-up after the other warm-ups, at about half of the first working weight.
    mutating func addWarmup(toExercise id: LoggedExercise.ID) {
        guard let index = exercises.firstIndex(where: { $0.id == id }) else { return }
        let half = (exercises[index].workSets.first?.weight ?? 0) / 2
        let position = exercises[index].sets.lastIndex(where: \.isWarmup).map { $0 + 1 } ?? 0
        exercises[index].sets.insert(
            WorkoutSet(reps: 10, weight: (half / 2.5).rounded(.down) * 2.5, warmup: true),
            at: position
        )
    }

    /// Turns a set into a warm-up, or back into a set that counts.
    mutating func toggleWarmup(id setID: WorkoutSet.ID, inExercise id: LoggedExercise.ID) {
        guard let exerciseIndex = exercises.firstIndex(where: { $0.id == id }),
              let setIndex = exercises[exerciseIndex].sets.firstIndex(where: { $0.id == setID }) else { return }
        exercises[exerciseIndex].sets[setIndex].warmup = exercises[exerciseIndex].sets[setIndex].isWarmup ? nil : true
    }

    /// Puts a suggested weight in every working set that is still to do. A heavier weight
    /// starts again at the bottom of the target reps.
    mutating func apply(_ suggestion: WeightSuggestion, toExercise id: LoggedExercise.ID) {
        guard let index = exercises.firstIndex(where: { $0.id == id }) else { return }
        for setIndex in exercises[index].sets.indices {
            let set = exercises[index].sets[setIndex]
            guard set.isOpen, set.isWarmup == false else { continue }
            exercises[index].sets[setIndex].weight = suggestion.weight
            if case .increase(_, let reps) = suggestion {
                exercises[index].sets[setIndex].reps = reps.lower
            }
        }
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

    /// Ticks every set that has reps, for a workout logged afterwards.
    mutating func completeOpenSets() {
        for exercise in exercises.indices {
            for set in exercises[exercise].sets.indices where exercises[exercise].sets[set].isOpen && exercises[exercise].sets[set].reps > 0 {
                exercises[exercise].sets[set].completed = true
            }
        }
    }

    /// Fills in the duration at the end of a live workout. Paused time does not count.
    func finished(at end: Date = .now, pausedSeconds: TimeInterval = 0) -> WorkoutSession {
        var session = self
        if isEditingPast != true {
            let minutes = Int(((end.timeIntervalSince(startDate) - pausedSeconds) / 60).rounded())
            session.durationMinutes = max(1, minutes)
        }
        session.isEditingPast = nil
        for index in session.exercises.indices {
            session.exercises[index].backup = nil
            session.exercises[index].isBackup = nil
        }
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
            exercise.workSets.contains(where: \.isOpen)
        }
        if let id, let index = exercises.firstIndex(where: { $0.id == id }) {
            if isOpen(exercises[index]) { return exercises[index] }
            if let next = exercises[(index + 1)...].first(where: isOpen) { return next }
        }
        return exercises.first(where: isOpen) ?? exercises.last
    }

    /// Warm-ups are left out of both counts.
    var totalSetCount: Int { exercises.reduce(0) { $0 + $1.workSets.count } }

    var finishedSetCount: Int {
        exercises.reduce(0) { total, exercise in total + exercise.workSets.count { $0.isOpen == false } }
    }
}
