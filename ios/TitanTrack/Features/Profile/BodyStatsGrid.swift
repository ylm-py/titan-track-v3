import SwiftUI

/// Age, height, weight and BMI in a 2 × 2 grid; goal weight underneath.
struct BodyStatsGrid: View {
    @Binding var profile: UserProfile
    let isEditing: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            grid
            BMINote()
        }
    }

    private var grid: some View {
        Grid(horizontalSpacing: Theme.spacing, verticalSpacing: Theme.spacing) {
            GridRow {
                StatBox(title: "Age", value: $profile.age, unit: "yrs", isEditing: isEditing)
                StatBox(title: "Height", value: $profile.height, unit: "cm", isEditing: isEditing)
            }
            GridRow {
                StatBox(title: "Weight", value: $profile.weight, unit: "kg", isEditing: isEditing, decimals: 2...2)
                BMIBox(height: profile.height, weight: profile.weight)
            }
            GridRow {
                StatBox(title: "Goal weight", value: $profile.goalWeight, unit: "kg", isEditing: isEditing, decimals: 0...2)
                    .gridCellColumns(2)
            }
        }
    }
}
