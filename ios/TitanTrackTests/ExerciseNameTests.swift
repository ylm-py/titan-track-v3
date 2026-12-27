import Testing
@testable import TitanTrack

struct ExerciseNameTests {
    @Test(arguments: zip(
        ["lever seated leg curl", "sled hack squat", "barbell full squat", "pull-up", "leverage press"],
        ["Seated Leg Curl", "Hack Squat", "Barbell Full Squat", "Pull-Up", "Leverage Press"]
    ))
    func plainNames(catalogName: String, expected: String) {
        #expect(catalogName.plainExerciseName == expected)
    }

    @Test(arguments: zip(["leverage machine", "sled machine", "body weight", "ez barbell"], ["Machine", "Machine", "Body weight", "EZ bar"]))
    func plainEquipment(catalogName: String, expected: String) {
        #expect(catalogName.plainEquipmentName == expected)
    }

    @Test func deletingARoutineFreesItsPlanDays() {
        var program = Program.empty()
        program.days[6].templateId = Fixtures.upperA.id
        var state = AppState(templates: [Fixtures.upperA], program: program)

        state.deleteTemplate(Fixtures.upperA.id)

        #expect(state.templates.isEmpty)
        #expect(state.program?.days[6].templateId == nil)
    }
}
