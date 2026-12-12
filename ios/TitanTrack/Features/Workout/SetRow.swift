import SwiftUI

/// One set: weight, reps and the tick button.
///
/// Ticking with reps marks it done and starts the rest. Ticking at 0 reps marks it
/// missed (red cross): it stays in the log but never counts. Tap again to undo.
struct SetRow: View {
    let number: Int
    let set: WorkoutSet
    var focusedField: FocusState<SetField?>.Binding
    let onToggle: () -> Void
    let onEdit: (Int, Double) -> Void

    @State private var weight: Double
    @State private var reps: Int

    init(
        number: Int,
        set: WorkoutSet,
        focusedField: FocusState<SetField?>.Binding,
        onToggle: @escaping () -> Void,
        onEdit: @escaping (Int, Double) -> Void
    ) {
        self.number = number
        self.set = set
        self.focusedField = focusedField
        self.onToggle = onToggle
        self.onEdit = onEdit
        _weight = State(initialValue: set.weight)
        _reps = State(initialValue: set.reps)
    }

    var body: some View {
        HStack(spacing: Theme.spacing) {
            Text("\(number)")
                .font(.headline)
                .foregroundStyle(.secondary)
                .frame(minWidth: 24)
            LabeledField(unit: "kg") {
                TextField("Weight", value: $weight, format: .number)
                    .keyboardType(.decimalPad)
                    .focused(focusedField, equals: .weight(set.id))
            }
            LabeledField(unit: "reps") {
                TextField("Reps", value: $reps, format: .number)
                    .keyboardType(.numberPad)
                    .focused(focusedField, equals: .reps(set.id))
            }
            Button(toggleLabel, systemImage: symbol, action: onToggle)
                .labelStyle(.iconOnly)
                .font(.title)
                .foregroundStyle(tint)
                .frame(minWidth: 44, minHeight: 44)
                .buttonStyle(.plain)
                .contentTransition(.symbolEffect(.replace))
        }
        .opacity(set.isMissed ? 0.6 : 1)
        .onChange(of: weight) { commit() }
        .onChange(of: reps) { commit() }
        .onChange(of: set) { _, newValue in
            // Keep the fields in step when the set changes elsewhere (another device).
            if newValue.weight != weight { weight = newValue.weight }
            if newValue.reps != reps { reps = newValue.reps }
        }
    }

    private func commit() {
        guard weight != set.weight || reps != set.reps else { return }
        onEdit(max(0, reps), max(0, weight))
    }

    private var symbol: String {
        if set.completed { "checkmark.circle.fill" } else if set.isMissed { "xmark.circle.fill" } else { "circle" }
    }

    private var tint: Color {
        if set.completed { .green } else if set.isMissed { .red } else { .secondary }
    }

    private var toggleLabel: String {
        if set.completed { "Set \(number) done. Tap to undo" } else if set.isMissed { "Set \(number) missed. Tap to undo" } else { "Mark set \(number) done" }
    }
}
