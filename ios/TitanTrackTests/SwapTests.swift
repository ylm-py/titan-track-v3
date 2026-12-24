import Testing
@testable import TitanTrack

struct SwapTests {
    private func exercise(_ id: String, target: String = "pectorals", helpers: [String] = []) -> Exercise {
        Exercise(id: id, name: id, muscleGroup: "Chest", category: "chest", equipment: "cable", target: target, secondaryMuscles: helpers, steps: [])
    }

    @Test func putsKnownThenCommonThenSimilarExercisesFirst() {
        let current = exercise("bench", helpers: ["triceps", "shoulders"])
        let catalog = [
            current, exercise("a rare one"), exercise("similar", helpers: ["triceps", "shoulders"]),
            exercise("common"), exercise("done before"), exercise("row", target: "lats"),
        ]
        let ranking = SwapRanking(current: current, logged: ["done before"], illustrated: ["common"])

        #expect(ranking.replacements(in: catalog).map(\.id) == ["done before", "common", "similar", "a rare one"])
    }

    @Test func remembersWhatTheGymDoesNotHave() {
        var gym = GymEquipment()
        #expect(gym.has("barbell"))
        gym.set("barbell", isAvailable: false)
        gym.set("bosu ball", isAvailable: false)
        let saved = GymEquipment(rawValue: gym.rawValue)
        #expect(saved == gym)
        #expect(saved.has("barbell") == false)
        gym.set("barbell", isAvailable: true)
        gym.set("bosu ball", isAvailable: true)
        #expect(gym == GymEquipment())
    }
}
