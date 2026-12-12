import SwiftUI

/// The weekly plan: which routine to train on each day.
struct PlanView: View {
    @Environment(StateStore.self) private var store

    var body: some View {
        NavigationStack {
            List {
                if let program = store.state.program {
                    Section {
                        ForEach(orderedDays(of: program)) { day in
                            PlanDayRow(day: day, templates: store.state.templates, onChange: assign)
                        }
                    } header: {
                        Text(program.name)
                    } footer: {
                        Text("Changes sync with the website.")
                    }
                } else {
                    ContentUnavailableView {
                        Label("No plan yet", systemImage: "calendar.badge.plus")
                    } description: {
                        Text("Pick a routine for each training day.")
                    } actions: {
                        Button("Create plan", action: createPlan)
                            .buttonStyle(.borderedProminent)
                    }
                }
            }
            .navigationTitle("Plan")
        }
    }

    /// Starts the list on the locale's first weekday.
    private func orderedDays(of program: Program) -> [ProgramDay] {
        let first = Calendar.current.firstWeekday - 1
        return (0..<7).compactMap { program.day(for: (first + $0) % 7) }
    }

    private func createPlan() {
        store.update { $0.program = .empty(named: "My plan") }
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
