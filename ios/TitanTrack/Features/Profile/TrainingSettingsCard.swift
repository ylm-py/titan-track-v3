import SwiftUI

/// Reminders and the default rest time, kept on this phone.
struct TrainingSettingsCard: View {
    @AppStorage(ReminderSettings.enabledKey) private var remindersOn = false
    @AppStorage(ReminderSettings.timeKey) private var reminderTime = "17:00"
    @AppStorage(KeepScreenOnModifier.storageKey) private var keepScreenOn = true
    @AppStorage(WorkoutController.defaultRestKey) private var defaultRest = 90
    let onRemindersChanged: (Bool) async -> Bool
    let onTimeChanged: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            CardTitle(title: "Training", systemImage: "bell")
            Toggle("Workout reminders", isOn: $remindersOn)
            if remindersOn {
                DatePicker("Reminder time", selection: reminderDate, displayedComponents: .hourAndMinute)
            }
            Picker("Default rest", selection: $defaultRest) {
                ForEach(Theme.restOptions, id: \.self) { seconds in
                    Text(TargetFormatter.rest(seconds)).tag(seconds)
                }
            }
            .pickerStyle(.menu)
            Toggle("Keep the screen on during a workout", isOn: $keepScreenOn)
            Text("Reminders fire on the training days of your plan. The default rest is used when a routine has no rest target.")
                .font(AppFont.body(13, relativeTo: .caption))
                .foregroundStyle(Color.faint)
        }
        .font(AppFont.body(16))
        .foregroundStyle(Color.ink)
        .tint(Color.brand)
        .card()
        .onChange(of: remindersOn) { _, isOn in
            Task {
                if await onRemindersChanged(isOn) == false {
                    remindersOn = false
                }
            }
        }
        .onChange(of: reminderTime) {
            onTimeChanged()
        }
    }

    /// The stored "HH:mm" text shown as a time picker.
    private var reminderDate: Binding<Date> {
        Binding {
            let parts = reminderTime.split(separator: ":").compactMap { Int($0) }
            return Calendar.current.date(from: DateComponents(hour: parts.first ?? 17, minute: parts.last ?? 0)) ?? .now
        } set: { date in
            let components = Calendar.current.dateComponents([.hour, .minute], from: date)
            let hour = (components.hour ?? 17).formatted(.number.precision(.integerLength(2)))
            let minute = (components.minute ?? 0).formatted(.number.precision(.integerLength(2)))
            reminderTime = "\(hour):\(minute)"
        }
    }
}
