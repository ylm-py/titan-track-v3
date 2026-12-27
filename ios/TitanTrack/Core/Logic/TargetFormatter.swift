import Foundation

/// Text for targets and rest times. Mirrors `formatRest` and `formatTarget` on the web.
nonisolated enum TargetFormatter {
    /// "45s", "2 min", "1:30".
    static func rest(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let remainder = seconds % 60
        if minutes == 0 { return "\(remainder)s" }
        return remainder == 0 ? "\(minutes) min" : "\(minutes):\(remainder.formatted(.number.precision(.integerLength(2))))"
    }

    /// "4 sets of 5–7 reps", "3 sets of 10 each leg", "3 sets".
    static func amount(sets: Int, reps: String?) -> String {
        let count = "\(sets) \(sets == 1 ? "set" : "sets")"
        guard let reps else { return count }
        // Free text such as "10 each leg" or "30 s" already has its own words.
        return "\(count) of \(reps)\(reps.contains(where: \.isLetter) ? "" : " reps")"
    }

    /// "4 × 5–7 · rest 3 min · start 40–50 kg", or an empty string when there is no target.
    static func summary(sets: Int, target: ExerciseTarget?) -> String {
        let clean = (target ?? ExerciseTarget()).cleaned
        guard clean.isEmpty == false else { return "" }
        let parts = [
            clean.reps.map { "\(sets) × \($0)" } ?? "\(sets) sets",
            clean.restSeconds.map { "rest \(rest($0))" } ?? "",
            clean.note ?? "",
        ]
        return parts.filter { $0.isEmpty == false }.joined(separator: " · ")
    }
}
