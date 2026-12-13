import SwiftUI

/// The website's page background: the canvas colour, a faint 44 pt grid and a warm
/// glow from the top.
struct AppBackground: View {
    var body: some View {
        Color.canvas
            .overlay {
                Canvas { context, size in
                    var path = Path()
                    var x = 0.0
                    while x <= size.width {
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: size.height))
                        x += Theme.gridSize
                    }
                    var y = 0.0
                    while y <= size.height {
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: size.width, y: y))
                        y += Theme.gridSize
                    }
                    context.stroke(path, with: .color(.line.opacity(0.35)), lineWidth: 1)
                }
            }
            .overlay(alignment: .top) {
                EllipticalGradient(colors: [.brand.opacity(0.08), .clear], center: .top, startRadiusFraction: 0, endRadiusFraction: 0.6)
                    .frame(height: 520)
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}

extension View {
    /// Puts the website background behind a screen, including lists and forms.
    func appBackground() -> some View {
        scrollContentBackground(.hidden)
            .background { AppBackground() }
    }
}
