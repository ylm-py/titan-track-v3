import SwiftUI
import WidgetKit

/// Today's routine, "workout done", or rest day, on the home screen and lock screen.
struct TodayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: AppGroup.todayWidgetKind, provider: TodayProvider()) { entry in
            TodayWidgetView(entry: entry)
                .containerBackground(for: .widget) { Color.surface }
                .widgetURL(URL(string: entry.snapshot.activeWorkout == nil ? "titantrack://today" : "titantrack://workout"))
        }
        .configurationDisplayName("Today's workout")
        .description("What to train today, and when it is done.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline])
    }
}
