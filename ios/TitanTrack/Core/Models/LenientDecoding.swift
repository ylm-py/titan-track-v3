import Foundation

// The web app writes plain JavaScript numbers, so a field the iOS app treats as an
// integer can come back from Firestore as a double (for example 8.0). These helpers
// accept both, so one odd value never makes the whole document unreadable.
nonisolated extension KeyedDecodingContainer {
    func decodeInt(forKey key: Key) throws -> Int {
        if let value = try? decode(Int.self, forKey: key) {
            return value
        }
        return Int(try decode(Double.self, forKey: key).rounded())
    }

    func decodeIntIfPresent(forKey key: Key) throws -> Int? {
        guard contains(key), try decodeNil(forKey: key) == false else { return nil }
        return try decodeInt(forKey: key)
    }
}
