import SwiftUI

/// Past workouts, newest first.
struct HistoryView: View {
    @Environment(StateStore.self) private var store

    var body: some View {
        NavigationStack {
            List {
                ForEach(sortedHistory) { session in
                    NavigationLink(value: session.id) {
                        HistoryRow(session: session)
                    }
                }
            }
            .overlay {
                if store.state.history.isEmpty {
                    ContentUnavailableView("No workouts yet", systemImage: "clock", description: Text("Finished workouts show up here."))
                }
            }
            .navigationTitle("History")
            .navigationDestination(for: String.self) { id in
                SessionDetailView(sessionID: id)
            }
        }
    }

    private var sortedHistory: [WorkoutSession] {
        store.state.history.sorted { $0.startDate > $1.startDate }
    }
}
