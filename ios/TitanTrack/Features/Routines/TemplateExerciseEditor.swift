import SwiftUI

/// Sets, reps, rest and note for one exercise in the routine editor.
struct TemplateExerciseEditor: View {
    @Environment(ExerciseCatalog.self) private var catalog
    @Binding var exercise: TemplateExercise

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.smallSpacing) {
            let activation = catalog.activation(for: exercise.exerciseId, group: exercise.muscleGroup)
            HStack(spacing: 12) {
                BodyMapPair(levels: activation.levels, height: 68)
                VStack(alignment: .leading, spacing: 2) {
                    Text(exercise.name.uppercased())
                        .font(AppFont.display(18, .bold, relativeTo: .headline))
                        .foregroundStyle(Color.ink)
                    MuscleNames(activation: activation)
                }
            }
            Stepper("^[\(exercise.targetSets) set](inflect: true)", value: $exercise.targetSets, in: 1...10)
            TextField("Reps, e.g. 6–8", text: $exercise.reps.orEmpty)
            Picker("Rest", selection: $exercise.restSeconds) {
                Text("Default").tag(Int?.none)
                ForEach(Theme.restOptions, id: \.self) { seconds in
                    Text(TargetFormatter.rest(seconds)).tag(Int?.some(seconds))
                }
            }
            TextField("Note, e.g. start 40 kg", text: $exercise.note.orEmpty, axis: .vertical)
        }
        .padding(.vertical, 4)
    }
}
