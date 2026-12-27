import SwiftUI

/// Starts a routine, or says why it can't.
struct StartRoutineButton: View {
    @Environment(StateStore.self) private var store
    let onStart: () -> Void

    var body: some View {
        let isBusy = store.state.activeWorkout != nil
        Button(action: onStart) {
            Label(isBusy ? "Finish your workout first" : "Start routine", systemImage: "play.fill")
        }
        .buttonStyle(.brandFullWidth)
        .disabled(isBusy)
        .opacity(isBusy ? 0.5 : 1)
    }
}
