import SwiftUI

struct RestDayCard: View {
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: Theme.spacing) {
                IconTile(systemImage: "moon", tint: .cool)
                VStack(alignment: .leading, spacing: 2) {
                    Text("REST DAY")
                        .font(AppFont.display(22, .bold))
                        .foregroundStyle(Color.ink)
                    Text("No session scheduled today. Recover and refuel.")
                        .font(AppFont.body(14, relativeTo: .subheadline))
                        .foregroundStyle(Color.muted)
                }
                Spacer(minLength: 0)
            }
            .card()
        }
        .buttonStyle(.press)
    }
}
