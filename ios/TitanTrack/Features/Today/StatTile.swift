import SwiftUI

struct StatTile: View {
    let title: String
    let value: String
    let unit: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title.bold())
                .monospacedDigit()
            Text(unit)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .card()
    }
}
