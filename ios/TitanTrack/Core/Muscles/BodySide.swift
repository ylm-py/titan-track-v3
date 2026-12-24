import Foundation

nonisolated enum BodySide: String, CaseIterable, Identifiable, Sendable {
    case front, back

    var id: Self { self }
}
