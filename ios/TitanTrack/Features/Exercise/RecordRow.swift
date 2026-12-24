import SwiftUI

struct RecordRow: View {
    let title: String
    var detail: String?
    let value: String
    let date: Date

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppFont.body(15, .medium, relativeTo: .subheadline))
                    .foregroundStyle(Color.ink)
                Text([detail, date.formatted(.dateTime.day().month(.abbreviated).year())].compactMap(\.self).joined(separator: " · "))
                    .font(AppFont.body(13, relativeTo: .caption))
                    .foregroundStyle(Color.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(value)
                .font(AppFont.mono(17, .bold, relativeTo: .headline))
                .foregroundStyle(Color.brand)
        }
        .accessibilityElement(children: .combine)
    }
}
