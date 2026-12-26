import Foundation

/// Reads a typed bodyweight such as "72,35" or "72.35".
nonisolated enum BodyweightInput {
    /// Catches a forgotten comma: 7235 is not a weight.
    static let allowed = 20.0...400.0

    /// The text without anything past two decimals or a second comma.
    static func cleaned(_ text: String) -> String {
        var result = ""
        var decimals: Int?
        for character in text {
            if character == "," || character == "." {
                guard decimals == nil else { continue }
                decimals = 0
                result.append(character)
            } else if character.isASCII, character.isNumber {
                if let count = decimals {
                    guard count < 2 else { continue }
                    decimals = count + 1
                }
                result.append(character)
            }
        }
        return result
    }

    static func kilograms(from text: String) -> Double? {
        guard let value = Double(text.replacing(",", with: ".")), allowed.contains(value) else { return nil }
        return value
    }
}
