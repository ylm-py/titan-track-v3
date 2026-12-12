import Foundation

/// App-wide navigation: the selected tab and whether the workout screen is open.
@Observable
final class Navigator {
    var selectedTab = AppTab.today
    var isWorkoutPresented = false

    func openWorkout() {
        isWorkoutPresented = true
    }

    /// Handles `titantrack://workout` from the widget and the Live Activity.
    func handle(_ url: URL) {
        guard url.scheme == "titantrack" else { return }
        switch url.host() {
        case "workout": isWorkoutPresented = true
        case "plan": selectedTab = .plan
        default: selectedTab = .today
        }
    }
}
