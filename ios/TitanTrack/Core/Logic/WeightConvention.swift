import Foundation

/// What the logged number means for an exercise. Mirrors `utils/weightConvention.ts` on
/// the web.
nonisolated enum WeightConvention: Equatable, Sendable {
    /// The bar and the plates together. `defaultBar` is the usual bar in kilograms.
    case barAndPlates(defaultBar: Double)
    /// One dumbbell, not the pair.
    case oneDumbbell
    /// Machines, cables and body weight: the number needs no explaining.
    case plain

    /// Bars to choose from. 0 is a fixed bar, with its weight printed on it.
    static let bars: [Double] = [25, 20, 15, 10, 7.5, 0]

    /// - Parameter equipment: from the catalog. Empty when the catalog has not loaded, so the
    ///   name decides.
    init(equipment: String, name: String) {
        let text = equipment.isEmpty ? name.lowercased() : equipment
        self = if text.contains("ez bar") {
            .barAndPlates(defaultBar: 10)
        } else if text.contains("trap bar") {
            .barAndPlates(defaultBar: 25)
        } else if text.contains("barbell") {
            .barAndPlates(defaultBar: 20)
        } else if text.contains("dumbbell") {
            .oneDumbbell
        } else {
            .plain
        }
    }

    /// "40 kg = 20 kg bar + 10 kg per side".
    static func explanation(total: Double, bar: Double) -> String {
        if bar == 0 { return "Total weight of the bar" }
        if total <= 0 { return "Log bar and plates together" }
        if total < bar { return "\(WeightFormat.plates(total)) is less than a \(WeightFormat.plates(bar)) bar" }
        if total == bar { return "\(WeightFormat.plates(total)) = the empty bar" }
        return "\(WeightFormat.plates(total)) = \(WeightFormat.plates(bar)) bar + \(WeightFormat.plates((total - bar) / 2)) per side"
    }
}
