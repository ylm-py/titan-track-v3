import SwiftUI

nonisolated extension Path {
    /// Reads "M x y L x y C x y x y x y Z", the only commands `buildBodyMap.mjs` writes.
    init(absoluteCommands text: String) {
        self.init()
        var tokens = text.split(separator: " ")[...]

        func point() -> CGPoint {
            guard let x = tokens.popFirst().flatMap({ Double($0) }),
                  let y = tokens.popFirst().flatMap({ Double($0) }) else { return .zero }
            return CGPoint(x: x, y: y)
        }

        while let command = tokens.popFirst() {
            switch command {
            case "M": move(to: point())
            case "L": addLine(to: point())
            case "C":
                let (control1, control2, end) = (point(), point(), point())
                addCurve(to: end, control1: control1, control2: control2)
            default: closeSubpath()
            }
        }
    }
}
