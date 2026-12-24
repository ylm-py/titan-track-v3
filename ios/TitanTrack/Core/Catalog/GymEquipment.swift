import Foundation

/// The equipment your gym doesn't have, remembered on this phone. Storing what is missing
/// means that new kinds of equipment show up by default.
nonisolated struct GymEquipment: RawRepresentable, Equatable, Sendable {
    static let storageKey = "hiddenEquipment"

    private(set) var hidden: Set<String> = []

    init() {}

    init(rawValue: String) {
        hidden = Set(rawValue.split(separator: "|").map(String.init))
    }

    var rawValue: String {
        hidden.sorted().joined(separator: "|")
    }

    func has(_ equipment: String) -> Bool {
        hidden.contains(equipment) == false
    }

    mutating func set(_ equipment: String, isAvailable: Bool) {
        if isAvailable {
            hidden.remove(equipment)
        } else {
            hidden.insert(equipment)
        }
    }
}
