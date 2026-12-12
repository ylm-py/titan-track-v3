import SwiftUI

struct ExerciseListCard: View {
    @Environment(ExerciseCatalog.self) private var catalog

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            CardTitle(title: "Exercise list", systemImage: "dumbbell")
            HStack {
                Text("\(Text(catalog.exercises.count, format: .number).font(AppFont.mono(20, .bold))) exercises on this phone")
                    .font(AppFont.body(15))
                    .foregroundStyle(Color.muted)
                Spacer()
                Button("Update", systemImage: "arrow.clockwise") {
                    Task { await catalog.refresh() }
                }
                .font(AppFont.body(15, .semibold))
                .foregroundStyle(Color.brand)
                .disabled(catalog.isLoading)
            }
        }
        .card()
        .task { await catalog.loadIfNeeded() }
    }
}
