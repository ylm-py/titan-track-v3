import SwiftUI

/// The program's seven days, Monday first like the website, each with a routine menu.
struct PlanWeekSection: View {
    @Environment(StateStore.self) private var store
    let program: Program
    let onAssign: (String?, Int) -> Void
    let onRemove: () -> Void
    @State private var isConfirmingRemove = false

    private static let weekOrder = [1, 2, 3, 4, 5, 6, 0]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    SectionTitle(title: program.name)
                    Text("Every week. Tap a day to assign one of your routines.")
                        .font(AppFont.body(13, relativeTo: .caption))
                        .foregroundStyle(Color.muted)
                }
                Spacer()
                Button("Remove", systemImage: "trash") { isConfirmingRemove = true }
                    .font(AppFont.body(14, relativeTo: .subheadline))
                    .foregroundStyle(Color.muted)
                    .frame(minHeight: 44)
                    .confirmationDialog("Remove the weekly plan?", isPresented: $isConfirmingRemove, titleVisibility: .visible) {
                        Button("Remove plan", role: .destructive, action: onRemove)
                    } message: {
                        Text("Your routines and history stay.")
                    }
            }
            VStack(spacing: Theme.smallSpacing) {
                ForEach(Self.weekOrder, id: \.self) { weekday in
                    if let day = program.day(for: weekday) {
                        PlanDayRow(day: day, templates: store.state.templates, onChange: onAssign)
                    }
                }
            }
        }
    }
}
