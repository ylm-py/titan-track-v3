import SwiftUI

struct ExercisePickerRow: View {
    let exercise: Exercise

    var body: some View {
        HStack(spacing: Theme.spacing) {
            BodyMapPair(levels: exercise.activation.levels, height: 76)
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name.plainExerciseName)
                    .font(AppFont.body(17, .semibold, relativeTo: .headline))
                    .foregroundStyle(Color.ink)
                MuscleNames(activation: exercise.activation)
                Text(exercise.equipment.plainEquipmentName)
                    .font(AppFont.body(13, relativeTo: .caption))
                    .foregroundStyle(Color.faint)
            }
        }
        .contentShape(.rect)
    }
}
