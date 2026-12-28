import Foundation

/// Orders the exercises that can replace another one. Mirrors `utils/swaps.ts` on the web.
nonisolated struct SwapRanking: Sendable {
    let current: Exercise
    /// Exercises you logged before.
    let logged: Set<String>
    /// Exercises many people know: they have a drawing or are in `common-exercises.json`.
    let common: Set<String>

    func trainsSameMuscle(_ exercise: Exercise) -> Bool {
        exercise.target == current.target
    }

    /// Exercises for the same muscle, the best replacements first.
    func replacements(in exercises: [Exercise]) -> [Exercise] {
        let candidates = exercises.filter { trainsSameMuscle($0) && $0.id != current.id }
        let scores = Dictionary(candidates.map { ($0.id, score($0)) }, uniquingKeysWith: max)
        return candidates.sorted { first, second in
            let firstScore = scores[first.id] ?? 0
            let secondScore = scores[second.id] ?? 0
            return firstScore == secondScore ? first.name < second.name : firstScore > secondScore
        }
    }

    /// Known to you first, then common ones, then those with the same helper muscles.
    private func score(_ exercise: Exercise) -> Int {
        let sharedHelpers = Set(exercise.secondaryMuscles).intersection(current.secondaryMuscles).count
        var score = min(sharedHelpers, 3)
        if common.contains(exercise.id) { score += 4 }
        if logged.contains(exercise.id) { score += 8 }
        return score
    }
}
