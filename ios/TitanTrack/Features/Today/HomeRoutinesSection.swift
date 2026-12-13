import SwiftUI

/// "ROUTINES" on the home screen: one tap to start any routine.
struct HomeRoutinesSection: View {
    @Environment(StateStore.self) private var store
    let onStart: (WorkoutTemplate) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            SectionTitle(title: "Routines")
            if store.state.templates.isEmpty {
                EmptyCard(systemImage: "list.bullet.clipboard", title: "No routines yet.", message: "Build a workout, then save it as a routine to repeat it in one tap.")
            } else {
                VStack(spacing: 12) {
                    ForEach(store.state.templates) { template in
                        HomeRoutineRow(template: template, onStart: onStart)
                    }
                }
            }
        }
    }
}
