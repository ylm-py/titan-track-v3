import Foundation

/// A muscle area that can light up on the body map. Raw values are the region names in
/// `body-map.json`.
nonisolated enum Muscle: String, CaseIterable, Sendable {
    case chest
    case shoulders = "deltoids"
    case upperBack = "upper-back"
    case traps = "trapezius"
    case biceps
    case triceps
    case forearms = "forearm"
    case abs
    case obliques
    case lowerBack = "lower-back"
    case glutes = "gluteal"
    case quads = "quadriceps"
    case hamstrings = "hamstring"
    case adductors
    case calves
    case shins = "tibialis"
    case neck

    /// The names the exercise catalog uses, for main and helper muscles. The artwork has no
    /// own area for the lats, so they light up with the upper back. Hip flexors, ankles and
    /// feet have no area at all: they are named in the text but never drawn.
    private static let catalogNames: [String: Muscle] = [
        "pectorals": .chest, "chest": .chest, "upper chest": .chest,
        "delts": .shoulders, "shoulders": .shoulders, "deltoids": .shoulders, "rear deltoids": .shoulders, "rotator cuff": .shoulders,
        "upper back": .upperBack, "back": .upperBack, "lats": .upperBack, "latissimus dorsi": .upperBack, "rhomboids": .upperBack,
        "traps": .traps, "trapezius": .traps,
        "biceps": .biceps, "brachialis": .biceps,
        "triceps": .triceps,
        "forearms": .forearms, "wrists": .forearms, "wrist flexors": .forearms, "wrist extensors": .forearms, "hands": .forearms, "grip muscles": .forearms,
        "abs": .abs, "core": .abs, "abdominals": .abs, "lower abs": .abs,
        "obliques": .obliques, "serratus anterior": .obliques,
        "spine": .lowerBack, "lower back": .lowerBack,
        "glutes": .glutes, "abductors": .glutes,
        "quads": .quads, "quadriceps": .quads,
        "hamstrings": .hamstrings,
        "adductors": .adductors, "groin": .adductors, "inner thighs": .adductors,
        "calves": .calves, "soleus": .calves,
        "shins": .shins,
        "levator scapulae": .neck, "sternocleidomastoid": .neck,
    ]

    init?(catalogName: String) {
        guard let muscle = Self.catalogNames[catalogName.lowercased()] else { return nil }
        self = muscle
    }

    var name: String {
        switch self {
        case .chest: "Chest"
        case .shoulders: "Shoulders"
        case .upperBack: "Upper back and lats"
        case .traps: "Traps"
        case .biceps: "Biceps"
        case .triceps: "Triceps"
        case .forearms: "Forearms"
        case .abs: "Abs"
        case .obliques: "Obliques"
        case .lowerBack: "Lower back"
        case .glutes: "Glutes"
        case .quads: "Quads"
        case .hamstrings: "Hamstrings"
        case .adductors: "Inner thighs"
        case .calves: "Calves"
        case .shins: "Shins"
        case .neck: "Neck"
        }
    }
}
