import SwiftUI

/// The sheet that logs or changes a weigh-in: the weight with two decimals, and the day,
/// which can be any day up to today.
struct WeighInEditor: View {
    @Environment(StateStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isWeightFocused: Bool
    @State private var text: String
    @State private var day: Date
    @State private var isConfirmingDelete = false
    private let point: WeightPoint?

    init(target: WeighInTarget) {
        point = target.point
        _text = State(initialValue: target.point.map { WeightFormat.bodyweightNumber($0.weight) } ?? "")
        _day = State(initialValue: target.point?.date ?? .now)
    }

    var body: some View {
        let weight = BodyweightInput.kilograms(from: text)
        NavigationStack {
            Form {
                Section {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.smallSpacing) {
                        TextField("Weight", text: $text, prompt: Text(placeholder))
                            .keyboardType(.decimalPad)
                            .font(AppFont.mono(36, .bold, relativeTo: .largeTitle))
                            .foregroundStyle(Color.ink)
                            .focused($isWeightFocused)
                            .accessibilityLabel("Weight in kilograms")
                        Text("kg")
                            .font(AppFont.body(17))
                            .foregroundStyle(Color.muted)
                            .accessibilityHidden(true)
                    }
                } footer: {
                    Text(footer)
                        .font(AppFont.body(13, relativeTo: .caption))
                        .foregroundStyle(Color.muted)
                }
                .listRowBackground(Color.surface)
                Section {
                    // Always open: a pop-up calendar jumps around when the keyboard closes.
                    DatePicker("Day", selection: $day, in: ...Date.now, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                }
                .listRowBackground(Color.surface)
                if point != nil {
                    Section {
                        Button("Delete weigh-in", role: .destructive) { isConfirmingDelete = true }
                            .font(AppFont.body(16, .semibold))
                            .foregroundStyle(Color.danger)
                            .confirmationDialog("Delete this weigh-in?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
                                Button("Delete", role: .destructive, action: delete)
                            }
                    }
                    .listRowBackground(Color.surface)
                }
            }
            .listSectionSpacing(.compact)
            .contentMargins(.top, Theme.smallSpacing, for: .scrollContent)
            .appBackground()
            .tint(Color.brand)
            .navigationTitle(point == nil ? "Log weight" : "Edit weigh-in")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save(weight) }
                        .disabled(weight == nil)
                }
            }
            .onChange(of: text) { _, typed in
                text = BodyweightInput.cleaned(typed)
            }
            .onAppear { isWeightFocused = point == nil }
        }
    }

    /// The last weight, as a reminder of what to type.
    private var placeholder: String {
        WeightFormat.bodyweightNumber(store.state.profile?.weight ?? 0)
    }

    private var footer: String {
        let replaced = store.state.weighIns(on: day, besides: point?.id).map { WeightFormat.bodyweight($0.weight) }
        let name = day.formatted(.dateTime.weekday(.wide).day().month(.wide))
        if replaced.isEmpty { return name }
        return "\(name): replaces \(replaced.formatted(.list(type: .and)))"
    }

    private func save(_ weight: Double?) {
        guard let weight else { return }
        store.update { $0.logBodyweight(weight, on: day, editing: point?.id) }
        dismiss()
    }

    private func delete() {
        guard let point else { return }
        store.update { $0.deleteBodyweight(point.id) }
        dismiss()
    }
}
