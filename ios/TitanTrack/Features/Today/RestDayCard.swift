import SwiftUI

struct RestDayCard: View {
    @Environment(Navigator.self) private var navigator
    let hasPlan: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.smallSpacing) {
            Label("Rest day", systemImage: "bed.double")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)
            Text(hasPlan ? "Recover today" : "No weekly plan yet")
                .font(.title2.bold())
            Text(hasPlan ? "Muscles grow between sessions. Hit your calories and protein." : "Set up your week so Today knows what to train.")
                .foregroundStyle(.secondary)
            if hasPlan == false {
                Button("Open plan", systemImage: "calendar", action: openPlan)
                    .buttonStyle(.bordered)
            }
        }
        .card()
    }

    private func openPlan() {
        navigator.selectedTab = .plan
    }
}
