import SwiftUI

/// "QUICK START": an empty workout, and Resume while one is running.
struct QuickStartSection: View {
    @Environment(StateStore.self) private var store
    @Environment(Navigator.self) private var navigator
    let onStartEmpty: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            SectionTitle(title: "Quick start")
            if let active = store.state.activeWorkout {
                ActionCard(
                    title: active.isEditingPast == true ? "Editing" : "Resume",
                    subtitle: active.name,
                    systemImage: "play.fill",
                    fill: .ok,
                    foreground: .white,
                    action: navigator.openWorkout
                )
            } else {
                ActionCard(
                    title: "Empty workout",
                    subtitle: "Build from scratch",
                    systemImage: "plus",
                    fill: .brand,
                    foreground: .onBrand,
                    action: onStartEmpty
                )
            }
        }
    }
}
