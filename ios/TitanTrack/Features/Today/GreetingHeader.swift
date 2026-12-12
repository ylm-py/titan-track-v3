import SwiftUI

struct GreetingHeader: View {
    let name: String?

    var body: some View {
        let firstName = name?.split(separator: " ").first.map(String.init) ?? ""
        VStack(alignment: .leading, spacing: 4) {
            Eyebrow(text: "Strength Journal")
            Text(firstName.isEmpty ? "Ready to work?" : "Ready to work,\n\(firstName)?")
                .font(AppFont.display(40, .extraBold, relativeTo: .largeTitle))
                .foregroundStyle(Color.ink)
                .lineSpacing(-6)
                .accessibilityAddTraits(.isHeader)
            Text("Log the lift. Earn the number.")
                .font(AppFont.body(16))
                .foregroundStyle(Color.muted)
                .padding(.top, 4)
        }
    }
}
