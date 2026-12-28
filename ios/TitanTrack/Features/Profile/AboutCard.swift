import SwiftUI

/// Privacy, help, licences and the way out.
struct AboutCard: View {
    @State private var isDeleting = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CardTitle(title: "About", systemImage: "info.circle")
                .padding(.bottom, Theme.smallSpacing)
            Link(destination: AppLinks.privacy) { AboutRow(title: "Privacy policy", systemImage: "arrow.up.right") }
            Divider().overlay(Color.line)
            Link(destination: AppLinks.support) { AboutRow(title: "Help and contact", systemImage: "arrow.up.right") }
            Divider().overlay(Color.line)
            NavigationLink(value: ProfileRoute.licenses) { AboutRow(title: "Licences", systemImage: "chevron.right") }
            Divider().overlay(Color.line)
            Button("Delete account", role: .destructive) { isDeleting = true }
                .font(AppFont.body(15, .semibold, relativeTo: .subheadline))
                .foregroundStyle(Color.danger)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            if let version {
                Text("Version \(version)")
                    .font(AppFont.body(13, relativeTo: .caption))
                    .foregroundStyle(Color.faint)
            }
        }
        .buttonStyle(.plain)
        .card()
        .sheet(isPresented: $isDeleting) { DeleteAccountView() }
    }

    private var version: String? {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
    }
}
