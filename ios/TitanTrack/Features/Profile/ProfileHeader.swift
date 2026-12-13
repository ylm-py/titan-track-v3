import SwiftUI

struct ProfileHeader: View {
    let isEditing: Bool
    let onEdit: () -> Void
    let onSave: () -> Void
    let onSignOut: () -> Void

    var body: some View {
        HStack {
            Text("PROFILE")
                .font(AppFont.display(32, .extraBold, relativeTo: .largeTitle))
                .foregroundStyle(Color.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if isEditing {
                Button("Save", systemImage: "checkmark", action: onSave)
                    .buttonStyle(.brand)
            } else {
                Button("Edit", systemImage: "gearshape", action: onEdit)
                    .font(AppFont.body(15, .semibold, relativeTo: .subheadline))
                    .foregroundStyle(Color.brand)
                    .frame(minHeight: 44)
            }
            Button("Sign out", systemImage: "rectangle.portrait.and.arrow.right", action: onSignOut)
                .labelStyle(.iconOnly)
                .foregroundStyle(Color.muted)
                .frame(width: 44, height: 44)
        }
    }
}
