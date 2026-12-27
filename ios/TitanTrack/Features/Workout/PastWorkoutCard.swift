import SwiftUI

/// When a past workout was done and how long it took. Shown while logging one afterwards
/// or editing one.
struct PastWorkoutCard: View {
    @Environment(WorkoutController.self) private var workout
    let session: WorkoutSession

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CardTitle(title: "Past workout", systemImage: "calendar")
            DatePicker("Date", selection: date, in: ...Date.now)
            Stepper("Duration: \(session.durationMinutes) min", value: duration, in: 5...300, step: 5)
            if session.exercises.contains(where: { $0.sets.contains { $0.isOpen && $0.reps > 0 } }) {
                Button("Tick all sets", systemImage: "checkmark.circle") {
                    workout.update { $0.completeOpenSets() }
                }
                .buttonStyle(OutlineButtonStyle(tint: .brand))
            }
        }
        .font(AppFont.body(16))
        .foregroundStyle(Color.ink)
        .tint(Color.brand)
        .card(padding: Theme.spacing)
    }

    private var date: Binding<Date> {
        Binding { session.startDate } set: { new in
            workout.update { $0.date = ISODate.string(from: new) }
        }
    }

    private var duration: Binding<Int> {
        Binding { session.durationMinutes } set: { new in
            workout.update { $0.durationMinutes = new }
        }
    }
}
