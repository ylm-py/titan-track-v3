import SwiftUI

/// The weekly plan, styled like the website's Program page.
struct PlanView: View {
    @Environment(StateStore.self) private var store
    @Environment(WorkoutController.self) private var workout
    @Environment(Navigator.self) private var navigator

    var body: some View {
        NavigationStack {
            TopBarScreen {
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.sectionSpacing) {
                        PageHeader(eyebrow: "Your plan", title: "Program")
                        if let program = store.state.program {
                            PlanTodaySection(onStart: start)
                            UpcomingDaysSection(program: program, onChange: change)
                            DeloadSection(program: program, onChange: change)
                            PlanWeekSection(program: program, onAssign: assign, onRemove: removePlan)
                        } else {
                            VStack(spacing: Theme.spacing) {
                                EmptyCard(systemImage: "calendar.badge.plus", title: "No plan yet", message: "Pick a routine for each training day. Today and the widget follow it.")
                                Button("Create plan", systemImage: "plus", action: createPlan)
                                    .buttonStyle(.brandFullWidth)
                            }
                        }
                    }
                    .padding(Theme.spacing)
                }
            }
        }
    }

    private func start(_ template: WorkoutTemplate) {
        if store.state.activeWorkout == nil {
            workout.start(template)
        }
        navigator.openWorkout()
    }

    private func createPlan() {
        store.update { $0.program = .empty(named: "My plan") }
    }

    private func removePlan() {
        store.update { $0.program = nil }
    }

    private func change(_ edit: (inout Program) -> Void) {
        store.update { state in
            guard var program = state.program else { return }
            edit(&program)
            state.program = program
        }
    }

    private func assign(_ templateID: String?, to weekday: Int) {
        store.update { state in
            guard var program = state.program,
                  let index = program.days.firstIndex(where: { $0.weekday == weekday }) else { return }
            program.days[index].templateId = templateID
            program.days[index].label = state.template(withID: templateID)?.name ?? "Rest"
            state.program = program
        }
    }
}
