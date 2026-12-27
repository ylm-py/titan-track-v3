import SwiftUI

/// Sets, reps, rest, note and backup for one exercise in the routine editor.
struct TemplateExerciseEditor: View {
    @Environment(ExerciseCatalog.self) private var catalog
    @Binding var exercise: TemplateExercise
    let onPickBackup: () -> Void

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
            HStack {
                Button(action: onPickBackup) {
                    Label(exercise.backup.map { "Backup: \($0.name)" } ?? "Add a backup exercise", systemImage: "arrow.triangle.2.circlepath")
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(.rect)
                }
                if exercise.backup != nil {
                    Button("Remove backup", systemImage: "xmark.circle.fill") { exercise.backup = nil }
                        .labelStyle(.iconOnly)
                        .foregroundStyle(Color.faint)
                        .frame(minWidth: 44, minHeight: 44)
                }
            }
            .buttonStyle(.borderless)
            .foregroundStyle(Color.brand)
        }
        .padding(.vertical, 4)
    }
}
