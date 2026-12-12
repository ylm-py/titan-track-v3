import Foundation
import Testing
@testable import TitanTrack

/// The iOS app shares one Firestore document with the web app, so the shape must
/// match exactly in both directions.
struct AppStateCodingTests {
    private let webJSON = """
    {
      "profile": null,
      "history": [{
        "id": "ws_1", "date": "2026-12-12T10:11:12.345Z", "name": "Bulk · Upper A", "durationMinutes": 69,
        "exercises": [{
          "id": "le_1", "exerciseId": "0025", "name": "barbell bench press",
          "target": { "reps": "5–7", "restSeconds": 180 },
          "sets": [
            { "id": "s1", "reps": 6, "weight": 42.5, "completed": true },
            { "id": "s2", "reps": 0, "weight": 40, "completed": false, "missed": true }
          ]
        }]
      }],
      "activeWorkout": null,
      "templates": [{
        "id": "tpl_a", "name": "Bulk · Upper A", "createdAt": "2026-12-01T00:00:00.000Z",
        "exercises": [{ "exerciseId": "0025", "name": "barbell bench press", "targetSets": 4.0, "reps": "5–7", "restSeconds": 180 }]
      }],
      "program": { "id": "p", "name": "Upper / Lower", "createdAt": "2026-12-01T00:00:00.000Z",
        "days": [{ "weekday": 0, "templateId": null, "label": "Rest" }, { "weekday": 6, "templateId": "tpl_a", "label": "Upper A" }] }
    }
    """

    @Test func readsTheWebDocument() throws {
        let state = try JSONDecoder().decode(AppState.self, from: Data(webJSON.utf8))

        #expect(state.profile == nil)
        #expect(state.bodyweightLog.isEmpty)
        let session = try #require(state.history.first)
        #expect(session.workingSetCount == 1)
        #expect(session.exercises[0].sets[0].weight == 42.5)
        #expect(session.exercises[0].sets[1].isMissed)
        #expect(state.templates[0].exercises[0].targetSets == 4)
        #expect(state.templates[0].exercises[0].target.restSeconds == 180)
        #expect(state.program?.day(for: 6)?.templateId == "tpl_a")
        #expect(state.program?.day(for: 0)?.templateId == nil)
        #expect(session.startDate == Date(timeIntervalSince1970: 1_797_070_272.345))
    }

    @Test func writesExplicitNullsTheWebValidatorNeeds() throws {
        var state = AppState()
        state.program = .empty()

        let object = try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as? [String: Any])

        #expect(object["profile"] is NSNull)
        #expect(object["activeWorkout"] is NSNull)
        let days = try #require((object["program"] as? [String: Any])?["days"] as? [[String: Any]])
        #expect(days.count == 7)
        #expect(days.allSatisfy { $0["templateId"] is NSNull })
    }

    @Test func leavesEmptyOptionalFieldsOut() throws {
        let set = WorkoutSet(reps: 5, weight: 40, completed: true)
        let exercise = TemplateExercise(exerciseId: "1", name: "squat", muscleGroup: nil, targetSets: 3)

        let setObject = try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(set)) as? [String: Any])
        let exerciseObject = try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(exercise)) as? [String: Any])

        #expect(setObject["missed"] == nil)
        #expect(exerciseObject["reps"] == nil)
        #expect(exerciseObject["restSeconds"] == nil)
        #expect(exerciseObject["muscleGroup"] == nil)
    }

    @Test func roundTripsWithoutChanges() throws {
        let state = try JSONDecoder().decode(AppState.self, from: Data(webJSON.utf8))
        let again = try JSONDecoder().decode(AppState.self, from: JSONEncoder().encode(state))

        #expect(again == state)
    }

    @Test func datesUseTheJavaScriptFormat() {
        let date = Date(timeIntervalSince1970: 1_797_070_272.345)
        #expect(ISODate.string(from: date) == "2026-12-12T10:11:12.345Z")
        #expect(ISODate.date(from: "2026-12-12T10:11:12Z") == Date(timeIntervalSince1970: 1_797_070_272))
    }
}
