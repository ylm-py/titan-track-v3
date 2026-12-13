import SwiftUI
import WidgetKit

@main
struct TitanTrackWidgetBundle: WidgetBundle {
    var body: some Widget {
        TodayWidget()
        WorkoutLiveActivity()
    }
}
