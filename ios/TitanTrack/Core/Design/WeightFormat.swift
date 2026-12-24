import Foundation

/// Every weight and volume shown in the app. Sums of decimal weights carry binary
/// leftovers (4002.0000000005), so numbers are rounded here and never printed raw.
/// Mirrors `utils/format.ts` on the web.
nonisolated enum WeightFormat {
    /// "40 kg", "62.5 kg", "4,002 kg".
    static func kilograms(_ value: Double) -> String {
        "\(number(value)) kg"
    }

    /// "1.25 kg": two decimals, for the smallest plates.
    static func plates(_ value: Double) -> String {
        "\(number(value, maxDecimals: 2)) kg"
    }

    /// One decimal at most, no trailing zeros.
    static func number(_ value: Double, maxDecimals: Int = 1) -> String {
        value.formatted(.number.precision(.fractionLength(0...maxDecimals)))
    }

    /// Chart axis ticks: "0", "500", "1.5k".
    static func compact(_ value: Double) -> String {
        abs(value) >= 1000 ? "\(number(value / 1000))k" : number(value)
    }
}
