import Foundation
import Testing
@testable import TitanTrack

/// What the App Store asks for and is easy to lose in a refactor.
struct ReleaseTests {
    @Test func privacyFileExplainsUserDefaults() throws {
        let url = try #require(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil)
        let manifest = try #require(plist as? [String: Any])
        let reasons = try #require(manifest["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        #expect(reasons.first?["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryUserDefaults")
        #expect(manifest["NSPrivacyTracking"] as? Bool == false)
    }

    @Test func licensesAndCommonExercisesAreInTheApp() {
        let names = License.load().flatMap(\.names)
        #expect(names.contains("Exercise data"))
        #expect(names.contains("firebase-ios-sdk"))
        #expect(CommonExercises.ids.contains("0025"))
    }

    @Test func eachAppleSignInUsesANewNonce() {
        let first = AppleNonce(), second = AppleNonce()
        #expect(first != second)
        #expect(first.raw.count == 64)
        #expect(first.hash.count == 64)
        #expect(first.hash != first.raw)
    }

    @Test func formVideoLinkEscapesTheName() {
        #expect(FormVideo.searchURL(for: "sled 45° leg press")?.absoluteString.contains("sled%2045%C2%B0%20leg%20press") == true)
    }
}
