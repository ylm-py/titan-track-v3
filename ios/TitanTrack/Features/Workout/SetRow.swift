import SwiftUI

/// One set: weight, reps and the tick button, tinted green when done and red when
/// missed, like the website.
///
/// Ticking with reps marks it done and starts the rest. Ticking at 0 reps marks it
/// missed: it stays in the log but never counts. Tap again to undo.
struct SetRow: View {
    static let numberWidth = 28.0
    static let previousWidth = 58.0
    static let buttonSize = 44.0

    let number: Int
    let set: WorkoutSet
    let previous: WorkoutSet?
    let canDelete: Bool
    var focusedField: FocusState<SetField?>.Binding
    let onToggle: () -> Void
    let onDelete: () -> Void
    let onEdit: (Int, Double) -> Void

    @State private var weight: Double
    @State private var reps: Int

    init(
        number: Int,
        set: WorkoutSet,
        previous: WorkoutSet?,
        canDelete: Bool,
        focusedField: FocusState<SetField?>.Binding,
        onToggle: @escaping () -> Void,
        onDelete: @escaping () -> Void,
        onEdit: @escaping (Int, Double) -> Void
    ) {
        self.number = number
        self.set = set
        self.previous = previous
        self.canDelete = canDelete
        self.focusedField = focusedField
        self.onToggle = onToggle
        self.onDelete = onDelete
        self.onEdit = onEdit
        _weight = State(initialValue: set.weight)
        _reps = State(initialValue: set.reps)
    }

    var body: some View {
        HStack(spacing: 10) {
            Menu {
                Button("Delete set \(number)", systemImage: "trash", role: .destructive, action: onDelete)
                    .disabled(canDelete == false)
            } label: {
                Text("\(number)")
                    .font(AppFont.body(16, .medium))
                    .foregroundStyle(Color.muted)
                    .frame(width: Self.numberWidth, height: Self.buttonSize)
            }
            .accessibilityLabel("Set \(number) options")

            PreviousSetText(previous: previous, current: set)
                .frame(width: Self.previousWidth)

            DecimalField(title: "Weight for set \(number)", value: $weight)
                .focused(focusedField, equals: .weight(set.id))
            NumberField(title: "Reps for set \(number)", value: $reps)
                .focused(focusedField, equals: .reps(set.id))

            Button(toggleLabel, systemImage: set.isMissed ? "xmark" : "checkmark", action: onToggle)
                .labelStyle(.iconOnly)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(set.completed || set.isMissed ? Color.white : Color.muted)
                .frame(width: Self.buttonSize, height: Self.buttonSize)
                .background(toggleFill, in: .rect(cornerRadius: 6))
                .overlay {
                    if set.completed == false && set.isMissed == false {
                        RoundedRectangle(cornerRadius: 6).strokeBorder(Color.line, lineWidth: 1)
                    }
                }
                .sensoryFeedback(.impact(weight: .light), trigger: set.completed)
        }
        .padding(Theme.smallSpacing)
        .background(rowFill, in: .rect(cornerRadius: Theme.smallCornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.smallCornerRadius).strokeBorder(rowBorder, lineWidth: 1)
        }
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

    private var rowFill: Color {
        if set.completed { .ok.opacity(0.1) } else if set.isMissed { .danger.opacity(0.1) } else { .canvas }
    }

    private var rowBorder: Color {
        if set.completed { .ok.opacity(0.3) } else if set.isMissed { .danger.opacity(0.3) } else { .clear }
    }

    private var toggleFill: Color {
        if set.completed { .ok } else if set.isMissed { .danger.opacity(0.8) } else { .surface }
    }

    private var toggleLabel: String {
        if set.completed { "Set \(number) done. Tap to undo" } else if set.isMissed { "Set \(number) missed. Tap to undo" } else { "Mark set \(number) done" }
    }
}
