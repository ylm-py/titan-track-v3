import SwiftUI

/// Says what the logged number includes: bar and plates together, or one dumbbell. The bar
/// is remembered for each exercise on this phone, since a curl bar is not a bench bar.
struct WeightNote: View {
    /// The weight to explain, normally the next set's.
    let weight: Double
    private let convention: WeightConvention
    @AppStorage private var bar: Double

    init(exerciseID: String, convention: WeightConvention, weight: Double) {
        self.weight = weight
        self.convention = convention
        let usual = if case .barAndPlates(let defaultBar) = convention { defaultBar } else { 0.0 }
        _bar = AppStorage(wrappedValue: usual, "barWeight.\(exerciseID)")
    }

    var body: some View {
        switch convention {
        case .barAndPlates:
            Menu {
                Picker("Bar", selection: $bar) {
                    ForEach(WeightConvention.bars, id: \.self) { bar in
                        Text(bar == 0 ? "Fixed bar, no plates" : "\(WeightFormat.plates(bar)) bar").tag(bar)
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(WeightConvention.explanation(total: weight, bar: bar))
                        .multilineTextAlignment(.leading)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Color.faint)
                }
                .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
                .contentShape(.rect)
            }
            .modifier(WeightNoteStyle())
            .accessibilityHint("Changes the bar")
        case .oneDumbbell:
            Text("Log the weight of one dumbbell")
                .frame(maxWidth: .infinity, alignment: .leading)
                .modifier(WeightNoteStyle())
        case .plain:
            EmptyView()
        }
    }
}
