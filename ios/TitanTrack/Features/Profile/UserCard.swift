import SwiftUI

struct UserCard: View {
    @Binding var name: String
    let isEditing: Bool
    let email: String?

    var body: some View {
        HStack(spacing: 20) {
            Image(systemName: "person")
                .font(.system(size: 34))
                .foregroundStyle(Color.muted)
                .frame(width: 76, height: 76)
                .background(Color.surface2, in: .circle)
                .overlay {
                    Circle().strokeBorder(Color.canvas, lineWidth: 4)
                }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                if isEditing {
                    TextField("Name", text: $name)
                        .font(AppFont.body(20, .bold))
                        .padding(.horizontal, 8)
                        .frame(minHeight: 40)
                        .background(Color.canvas, in: .rect(cornerRadius: 6))
                        .overlay {
                            RoundedRectangle(cornerRadius: 6).strokeBorder(Color.line, lineWidth: 1)
                        }
                } else {
                    Text(name.isEmpty ? "Your name" : name)
                        .font(AppFont.body(20, .bold))
                        .foregroundStyle(Color.ink)
                }
                if let email {
                    Text(email)
                        .font(AppFont.body(14, relativeTo: .subheadline))
                        .foregroundStyle(Color.muted)
                        .lineLimit(1)
                }
            }
        }
        .card(padding: 24)
    }
}
