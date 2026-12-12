import SwiftUI

/// A bordered input on the canvas colour, like the website's forms.
struct AuthTextField: View {
    let title: String
    @Binding var text: String
    let isSecure: Bool

    var body: some View {
        VStack {
            if isSecure {
                SecureField(title, text: $text)
            } else {
                TextField(title, text: $text)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
        }
        .font(AppFont.body(17))
        .foregroundStyle(Color.ink)
        .padding(.horizontal, 12)
        .frame(minHeight: 48)
        .background(Color.canvas, in: .rect(cornerRadius: Theme.smallCornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.smallCornerRadius).strokeBorder(Color.line, lineWidth: 1)
        }
    }
}
