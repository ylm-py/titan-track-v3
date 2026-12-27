import SwiftUI

/// The sheet that starts a workout log for an earlier day: the day, then the routine.
struct PastWorkoutStartView: View {
    @Environment(StateStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var day = Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now
    let onPick: (WorkoutTemplate?, Date) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("Day", selection: $day, in: ...Date.now, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                }
                .listRowBackground(Color.surface)
                Section("What did you train?") {
                    ForEach(store.state.templates) { template in
                        Button(template.name) { pick(template) }
                    }
                    Button("Something else", systemImage: "plus") { pick(nil) }
                        .foregroundStyle(Color.brand)
                }
                .listRowBackground(Color.surface)
            }
            .font(AppFont.body(16))
            .foregroundStyle(Color.ink)
            .tint(Color.brand)
            .contentMargins(.top, Theme.smallSpacing, for: .scrollContent)
            .appBackground()
            .navigationTitle("Add past workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func pick(_ template: WorkoutTemplate?) {
        dismiss()
        onPick(template, day)
    }
}
