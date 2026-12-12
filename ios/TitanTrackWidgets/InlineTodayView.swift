import SwiftUI

struct InlineTodayView: View {
    let status: TodayStatus

    var body: some View {
        switch status {
        case .active(let name, _): Label(name, systemImage: "bolt.heart")
        case .done: Label("Workout done", systemImage: "checkmark.seal")
        case .planned(let name, _): Label(name, systemImage: "dumbbell")
        case .rest: Label("Rest day", systemImage: "bed.double")
        }
    }
}
