import SwiftUI

/// The "…" button of a routine: edit, or delete after a question.
struct RoutineMenu: View {
    @Environment(StateStore.self) private var store
    let template: WorkoutTemplate
    /// On a card it lines up with the arrows below. A toolbar button has its own size.
    var isOnCard = false
    @State private var editing: WorkoutTemplate?
    @State private var isConfirmingDelete = false

    var body: some View {
        Menu {
            Button("Edit routine", systemImage: "pencil") { editing = template }
            Button("Delete routine", systemImage: "trash", role: .destructive) { isConfirmingDelete = true }
        } label: {
            // The size belongs in here: a frame around the menu does not make it easier to hit.
            Label("Options for \(template.name)", systemImage: "ellipsis")
                .labelStyle(.iconOnly)
                .frame(width: isOnCard ? 44 : nil, height: isOnCard ? 44 : nil, alignment: .trailing)
                .contentShape(.rect)
        }
        .sheet(item: $editing, content: RoutineEditorView.init)
        .confirmationDialog("Delete \(template.name)?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                store.update { $0.deleteTemplate(template.id) }
            }
        } message: {
            Text("Plan days that use it become rest days. Past workouts stay.")
        }
    }
}
