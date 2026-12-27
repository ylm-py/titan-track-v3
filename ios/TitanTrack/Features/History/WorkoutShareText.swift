import Foundation

/// Plain-text summary for sharing a workout.
enum WorkoutShareText {
    static func make(for session: WorkoutSession) -> String {
        var lines = [
            "\(session.name) · \(session.startDate.formatted(date: .abbreviated, time: .omitted))",
            "\(session.durationMinutes) min · \(session.workingSetCount) sets · \(WeightFormat.kilograms(session.volume))",
            "",
        ]
        for exercise in session.exercises {
            let sets = exercise.sets.filter(\.isWorking).map { "\($0.weight.formatted())×\($0.reps)" }
            lines.append("\(exercise.displayName.plainExerciseName): \(sets.isEmpty ? "no sets" : sets.joined(separator: ", "))")
        }
        lines.append("")
        lines.append("Logged with TitanTrack")
        return lines.joined(separator: "\n")
    }
}
