import SwiftUI

/// The licences of the open source work inside the app.
struct LicensesView: View {
    @State private var licenses: [License] = []

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Theme.spacing) {
                Text("TitanTrack uses work that other people share for free. Thank you.")
                    .foregroundStyle(Color.muted)
                ForEach(licenses) { license in
                    DisclosureGroup {
                        Text(license.text)
                            .font(AppFont.mono(11, relativeTo: .caption2))
                            .foregroundStyle(Color.muted)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, Theme.smallSpacing)
                    } label: {
                        Text(license.id)
                            .font(AppFont.body(15, .semibold, relativeTo: .subheadline))
                            .foregroundStyle(Color.ink)
                            .multilineTextAlignment(.leading)
                    }
                    .tint(Color.muted)
                    .card()
                }
            }
            .font(AppFont.body(15))
            .padding(Theme.spacing)
        }
        .appBackground()
        .navigationTitle("Licences")
        .navigationBarTitleDisplayMode(.inline)
        .task { licenses = License.load() }
    }
}
