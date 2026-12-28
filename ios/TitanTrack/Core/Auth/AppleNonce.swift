import CryptoKit
import Foundation

/// A random text used once per sign-in. Apple gets its hash and Firebase the text itself,
/// so a stolen answer from Apple cannot be used again.
nonisolated struct AppleNonce: Equatable, Sendable {
    let raw: String

    init() {
        var generator = SystemRandomNumberGenerator()
        raw = (0..<32).map { _ in String(format: "%02x", UInt8.random(in: .min ... .max, using: &generator)) }.joined()
    }

    var hash: String {
        SHA256.hash(data: Data(raw.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}
