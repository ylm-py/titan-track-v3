import SwiftUI

/// Switches for the equipment your gym has.
struct EquipmentFilterView: View {
    @Environment(ExerciseCatalog.self) private var catalog
    @Binding var gym: GymEquipment

    var body: some View {
        let counts = Dictionary(grouping: catalog.exercises, by: \.equipment).mapValues(\.count)
        List {
            Section {
                ForEach(counts.keys.sorted(), id: \.self) { equipment in
                    Toggle(isOn: isAvailable(equipment)) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(equipment.capitalized)
                                .font(AppFont.body(16))
                                .foregroundStyle(Color.ink)
                            Text("^[\(counts[equipment] ?? 0) exercise](inflect: true)")
                                .font(AppFont.body(13, relativeTo: .caption))
                                .foregroundStyle(Color.muted)
                        }
                    }
                    .tint(Color.brand)
                }
            } footer: {
                Text("Exercises for equipment you switch off are hidden when you add or swap.")
                    .font(AppFont.body(13, relativeTo: .caption))
            }
            .listRowBackground(Color.surface)
        }
        .appBackground()
        .navigationTitle("My gym")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Show all") { gym = GymEquipment() }
                    .disabled(gym == GymEquipment())
            }
        }
    }

    private func isAvailable(_ equipment: String) -> Binding<Bool> {
        Binding { gym.has(equipment) } set: { gym.set(equipment, isAvailable: $0) }
    }
}
