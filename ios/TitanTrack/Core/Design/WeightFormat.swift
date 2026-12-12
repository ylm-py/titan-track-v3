import Foundation

/// "40 kg", "62.5 kg".
enum WeightFormat {
    static func kilograms(_ value: Double) -> String {
        "\(value.formatted(.number.precision(.fractionLength(0...1)))) kg"
    }
}
