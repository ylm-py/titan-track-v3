import SwiftUI

/// The privacy policy and help, readable before signing in.
struct LegalLinks: View {
    var body: some View {
        HStack(spacing: 20) {
            Link("Privacy policy", destination: AppLinks.privacy)
            Link("Help and contact", destination: AppLinks.support)
        }
        .font(AppFont.body(14, .semibold, relativeTo: .footnote))
        .foregroundStyle(Color.muted)
        .frame(maxWidth: .infinity, minHeight: 44)
    }
}
