import SwiftUI

/// The front and back body drawings, read once from `body-map.json`. The artwork is from
/// react-native-body-highlighter (MIT, see `body-map-license.txt`) and converted by
/// `scripts/buildBodyMap.mjs`.
nonisolated enum BodyArtwork {
    private struct Region: Decodable {
        let region: String
        let path: String
    }

    /// The size every shape is drawn in; views scale it to fit.
    static let size = CGSize(width: 628, height: 1252)

    /// Where each drawing starts in the artwork, which has both sides next to each other.
    private static let origins: [BodySide: CGPoint] = [.front: CGPoint(x: 50, y: 94), .back: CGPoint(x: 770, y: 94)]

    private static let shapesBySide: [BodySide: [BodyShape]] = {
        guard let url = Bundle.main.url(forResource: "body-map", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let regions = try? JSONDecoder().decode([String: [Region]].self, from: data) else { return [:] }
        return Dictionary(uniqueKeysWithValues: origins.map { side, origin in
            let shapes = (regions[side.rawValue] ?? []).map { region in
                BodyShape(
                    muscle: Muscle(rawValue: region.region),
                    path: Path(absoluteCommands: region.path).offsetBy(dx: -origin.x, dy: -origin.y)
                )
            }
            return (side, shapes)
        })
    }()

    static func shapes(for side: BodySide) -> [BodyShape] {
        shapesBySide[side] ?? []
    }
}
