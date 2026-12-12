import SwiftUI
import WidgetKit

struct TodayWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: TodayEntry

    var body: some View {
        let status = TodayStatus(snapshot: entry.snapshot, date: entry.date)
        switch family {
        case .accessoryInline:
            InlineTodayView(status: status)
        case .accessoryRectangular:
            RectangularTodayView(status: status)
        default:
            HomeTodayView(status: status, showsExercises: family == .systemMedium)
        }
    }
}
