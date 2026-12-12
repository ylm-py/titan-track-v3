import SwiftUI

struct RoutineRow: View {
    let template: WorkoutTemplate

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(template.name)
                .font(.headline)
            Text("^[\(template.exercises.count) exercise](inflect: true) · \(template.exercises.reduce(0) { $0 + $1.targetSets }) sets")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}
