import Foundation
import SwiftUI
import Testing
@testable import TitanTrack

struct MuscleTests {
    /// Every `target` in the catalog of 1,324 exercises.
    @Test(arguments: [
        "abs", "pectorals", "biceps", "glutes", "delts", "triceps", "upper back", "lats", "calves", "quads",
        "forearms", "hamstrings", "spine", "traps", "adductors", "serratus anterior", "abductors", "levator scapulae",
    ])
    func everyTargetLightsUpAnArea(target: String) {
        #expect(MuscleActivation(target: target, secondary: []).main.count == 1)
    }

    /// Every helper muscle in the catalog, except the ones the artwork has no area for.
    @Test(arguments: [
        "shoulders", "hamstrings", "forearms", "triceps", "biceps", "quadriceps", "calves", "glutes", "core", "chest",
        "obliques", "lower back", "rhomboids", "trapezius", "upper back", "traps", "deltoids", "rear deltoids", "brachialis",
        "back", "rotator cuff", "latissimus dorsi", "soleus", "wrists", "upper chest", "wrist flexors", "wrist extensors",
        "abdominals", "sternocleidomastoid", "hands", "groin", "grip muscles", "lower abs", "lats", "inner thighs", "shins",
    ])
    func everyHelperIsKnown(name: String) {
        #expect(Muscle(catalogName: name) != nil)
    }

    @Test func helpersWithoutAnAreaAreStillNamed() {
        let raise = MuscleActivation(target: "abs", secondary: ["hip flexors", "obliques"])

        #expect(raise.helpers == [.obliques])
        #expect(raise.helperNames == "hip flexors, obliques")
    }

    @Test func aMuscleIsNeverMainAndHelper() {
        let pulldown = MuscleActivation(target: "lats", secondary: ["biceps", "rhomboids"])

        #expect(pulldown.main == [.upperBack])
        #expect(pulldown.helpers == [.biceps])
        #expect(pulldown.levels == [.upperBack: 1, .biceps: 0.45])
        #expect(pulldown.mainName == "Lats")
    }

    @Test func theArtworkHasEveryMuscleOnOneSide() {
        let shapes = BodySide.allCases.flatMap(BodyArtwork.shapes)
        let bounds = CGRect(origin: .zero, size: BodyArtwork.size)

        #expect(Set(shapes.compactMap(\.muscle)) == Set(Muscle.allCases))
        #expect(shapes.allSatisfy { $0.path.isEmpty == false && bounds.contains($0.path.boundingRect) })
    }

    @Test func helpersCountHalf() {
        var load = MuscleLoad()
        load.add(4, of: MuscleActivation(target: "pectorals", secondary: ["triceps", "shoulders"]))
        load.add(3, of: MuscleActivation(target: "triceps", secondary: []))
        load.add(0, of: MuscleActivation(target: "calves", secondary: []))

        #expect(load.ranked.map(\.muscle) == [.triceps, .chest, .shoulders])
        #expect(load.ranked.map(\.sets) == [5, 4, 2])
        #expect(load.relativeLevels == [.triceps: 1, .chest: 1, .shoulders: 0.55])
        #expect(load.weeklyLevels == [.triceps: 0.55, .chest: 0.3, .shoulders: 0.3])
    }

    @Test func unknownExercisesFallBackToTheirGroup() {
        let catalog = ExerciseCatalog()

        #expect(catalog.activation(for: "gone", group: "Legs").main == [.quads, .hamstrings, .glutes])
        #expect(catalog.activation(for: "gone", group: "Cardio").levels.isEmpty)
        #expect(catalog.activation(for: "gone", group: nil).mainName.isEmpty)
    }

    @Test func aWeekIsSevenDaysEndingToday() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "UTC"))
        let now = try #require(ISODate.date(from: "2026-12-24T12:00:00.000Z"))
        let history = ["2026-12-24T23:00:00.000Z", "2026-12-18T00:00:00.000Z", "2026-12-17T23:59:00.000Z", "2026-12-09T10:00:00.000Z"].map {
            WorkoutSession(date: $0, name: "x")
        }

        func count(back: Int) -> Int {
            WorkoutAnalytics.sessions(in: history, during: WorkoutAnalytics.week(back: back, now: now, calendar: calendar)).count
        }

        let counts: [Int] = (0...2).map { count(back: $0) }
        #expect(counts == [2, 1, 1])
        #expect(count(back: 0) == WorkoutHistory.workoutsThisWeek(in: history, now: now, calendar: calendar))
        #expect(WorkoutAnalytics.oldestWeek(in: history, now: now, calendar: calendar) == 2)
    }
}
