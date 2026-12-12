import SwiftUI

/// Name and body stats, saved to the shared profile when edited.
struct ProfileStatsSection: View {
    @Environment(StateStore.self) private var store
    @State private var draft = UserProfile(name: "", age: 0, height: 0, weight: 0, goalWeight: 0)
    @State private var hasLoaded = false

    var body: some View {
        Section("Body") {
            TextField("Name", text: $draft.name)
            NumberRow(title: "Age", value: $draft.age, unit: "years")
            NumberRow(title: "Height", value: $draft.height, unit: "cm")
            NumberRow(title: "Weight", value: $draft.weight, unit: "kg")
            NumberRow(title: "Goal weight", value: $draft.goalWeight, unit: "kg")
            Button("Save", action: save)
                .disabled(draft == store.state.profile)
        }
        .onChange(of: store.state.profile, initial: true) { _, profile in
            if let profile, hasLoaded == false || profile != draft {
                draft = profile
                hasLoaded = true
            }
        }
    }

    /// Also logs the weight in the bodyweight history when it changed, like the web.
    private func save() {
        let profile = draft
        store.update { state in
            if state.profile?.weight != profile.weight, profile.weight > 0 {
                state.bodyweightLog.append(BodyweightEntry(id: RecordID.make("bw"), date: ISODate.string(from: .now), weight: profile.weight))
            }
            state.profile = profile
        }
    }
}
