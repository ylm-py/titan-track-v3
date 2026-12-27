import Foundation

nonisolated extension String {
    /// "Seated Leg Curl" for the catalog's "lever seated leg curl". "Lever" and "sled" are the
    /// catalog's words for two kinds of machine, which nobody at the gym uses. The equipment
    /// is shown next to the name where it matters.
    var plainExerciseName: String {
        let jargon = ["lever ", "sled "].first { lowercased().hasPrefix($0) }
        return String(dropFirst(jargon?.count ?? 0)).capitalized
    }

    /// "Machine" for the catalog's "leverage machine", "Body weight" for "body weight".
    var plainEquipmentName: String {
        switch lowercased() {
        case "leverage machine", "sled machine": "Machine"
        case "ez barbell": "EZ bar"
        case "olympic barbell": "Barbell"
        default: prefix(1).uppercased() + dropFirst()
        }
    }
}
