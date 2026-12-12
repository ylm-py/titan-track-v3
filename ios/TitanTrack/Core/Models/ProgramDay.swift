import Foundation

/// One weekday of the weekly plan. `templateId` is written as an explicit null on
/// rest days, because the web app's validator expects the key to exist.
nonisolated struct ProgramDay: Codable, Equatable, Identifiable, Sendable {
    /// 0 = Sunday … 6 = Saturday, like JavaScript's `Date.getDay()`.
    var weekday: Int
    var templateId: String?
    var label: String

    private enum CodingKeys: String, CodingKey {
        case weekday, templateId, label
    }

    var id: Int { weekday }

    init(weekday: Int, templateId: String?, label: String) {
        self.weekday = weekday
        self.templateId = templateId
        self.label = label
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        weekday = try container.decodeInt(forKey: .weekday)
        templateId = try container.decodeIfPresent(String.self, forKey: .templateId)
        label = try container.decode(String.self, forKey: .label)
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(weekday, forKey: .weekday)
        try container.encode(templateId, forKey: .templateId)
        try container.encode(label, forKey: .label)
    }
}
