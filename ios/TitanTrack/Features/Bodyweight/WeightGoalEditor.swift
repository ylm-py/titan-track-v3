import SwiftUI

/// The sheet for the goal weight and how fast to get there.
struct WeightGoalEditor: View {
    @Environment(StateStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var goalText: String
    @State private var direction: WeightDirection
    @State private var slowest: Double
    @State private var fastest: Double

    init(profile: UserProfile?) {
        let pace = profile?.weightPace
        let goal = profile?.goalWeight ?? 0
        let direction = WeightDirection(pace: pace)
        let range = pace ?? direction.usualPace ?? .gain
        _goalText = State(initialValue: goal > 0 ? WeightFormat.bodyweightNumber(goal) : "")
        _direction = State(initialValue: direction)
        // Shown as positive numbers in both directions: "lose 0.25 to 0.75".
        _slowest = State(initialValue: Swift.min(abs(range.min), abs(range.max)))
        _fastest = State(initialValue: Swift.max(abs(range.min), abs(range.max)))
    }

    var body: some View {
        let goal = BodyweightInput.kilograms(from: goalText)
        NavigationStack {
            Form {
                Section("Goal weight") {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.smallSpacing) {
                        TextField("Goal weight", text: $goalText, prompt: Text(WeightFormat.bodyweightNumber(0)))
                            .keyboardType(.decimalPad)
                            .font(AppFont.mono(28, .bold, relativeTo: .title))
                            .foregroundStyle(Color.ink)
                            .accessibilityLabel("Goal weight in kilograms")
                        Text("kg")
                            .foregroundStyle(Color.muted)
                            .accessibilityHidden(true)
                    }
                }
                .listRowBackground(Color.surface)
                Section {
                    Picker("Direction", selection: $direction) {
                        ForEach(WeightDirection.allCases, id: \.self) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    if direction == .gain || direction == .lose {
                        Stepper("At least \(WeightFormat.bodyweightNumber(slowest)) kg", value: $slowest, in: 0.05...1, step: 0.05)
                        Stepper("At most \(WeightFormat.bodyweightNumber(fastest)) kg", value: $fastest, in: 0.1...1.5, step: 0.05)
                    }
                } header: {
                    Text("Change per week")
                } footer: {
                    Text(direction.explanation)
                }
                .listRowBackground(Color.surface)
            }
            .font(AppFont.body(16))
            .foregroundStyle(Color.ink)
            .tint(Color.brand)
            .scrollDismissesKeyboard(.interactively)
            .appBackground()
            .navigationTitle("Weight goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save(goal) }
                        .disabled(goal == nil)
                }
            }
            .onChange(of: goalText) { _, typed in goalText = BodyweightInput.cleaned(typed) }
            .onChange(of: direction) { _, new in
                guard let pace = new.usualPace else { return }
                slowest = Swift.min(abs(pace.min), abs(pace.max))
                fastest = Swift.max(abs(pace.min), abs(pace.max))
            }
            .onChange(of: slowest) { _, new in fastest = Swift.max(fastest, new) }
            .onChange(of: fastest) { _, new in slowest = Swift.min(slowest, new) }
        }
    }

    private func save(_ goal: Double?) {
        guard let goal else { return }
        store.update { state in
            state.profile?.goalWeight = goal
            state.profile?.weightPace = direction.pace(from: slowest, to: fastest)
        }
        dismiss()
    }
}
