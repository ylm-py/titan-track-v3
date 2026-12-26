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

    /// "70.20 kg": always two decimals, so weigh-ins line up and small changes show.
    static func bodyweight(_ value: Double) -> String {
        "\(bodyweightNumber(value)) kg"
    }

    static func bodyweightNumber(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(2)).grouping(.never))
    }

    /// "+0.25", "-0.10" or "0.00".
    static func change(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(2)).sign(strategy: .always(includingZero: false)))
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
