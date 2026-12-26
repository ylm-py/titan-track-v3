import SwiftUI

/// Every weigh-in, newest first. Tap one to change it, swipe to delete it.
struct WeighInsView: View {
    @Environment(StateStore.self) private var store
    @State private var target: WeighInTarget?

    var body: some View {
        let points = WorkoutAnalytics.weightPoints(in: store.state.bodyweightLog)
        List {
            ForEach(points.reversed()) { point in
                Button { target = .existing(point) } label: {
                    WeighInRow(point: point)
                }
                .buttonStyle(.plain)
                .swipeActions {
                    Button("Delete", systemImage: "trash", role: .destructive) {
                        store.update { $0.deleteBodyweight(point.id) }
                    }
                }
            }
            .listRowBackground(Color.surface)
        }
        .overlay {
            if points.isEmpty {
                ContentUnavailableView("No weigh-ins yet", systemImage: "scalemass", description: Text("Log your weight to start the trend."))
            }
        }
        .appBackground()
        .navigationTitle("Weigh-ins")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Log weight", systemImage: "plus") { target = .new }
            }
        }
        .sheet(item: $target) { WeighInEditor(target: $0) }
    }
}
