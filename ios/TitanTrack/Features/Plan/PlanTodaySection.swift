import SwiftUI

/// "TODAY" on the plan page: a filled orange card to start today's routine.
struct PlanTodaySection: View {
    @Environment(StateStore.self) private var store
    let program: Program
    let onStart: (WorkoutTemplate) -> Void

    var body: some View {
        let template = store.state.template(withID: program.day(for: WorkoutHistory.weekday(of: .now))?.templateId)
        VStack(alignment: .leading, spacing: Theme.spacing) {
            SectionTitle(title: "Today")
            if let done = WorkoutHistory.todaysWorkout(in: store.state.history) {
                WorkoutDoneCard(session: done, onOpen: {})
            } else if let template {
                ActionCard(
                    title: template.name,
                    subtitle: "\(template.exercises.count) exercises · tap to start",
                    systemImage: "play.fill",
                    fill: .brand,
                    foreground: .onBrand,
                    action: { onStart(template) }
                )
            } else {
                HStack(spacing: Theme.spacing) {
                    IconTile(systemImage: "moon", tint: .cool)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("REST DAY")
                            .font(AppFont.display(22, .bold))
                            .foregroundStyle(Color.ink)
                        Text("Recover and refuel.")
                            .font(AppFont.body(14, relativeTo: .subheadline))
                            .foregroundStyle(Color.muted)
                    }
                }
                .card()
            }
        }
    }
}
