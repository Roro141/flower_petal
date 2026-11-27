import SwiftUI

/// The view outside the window and the coverings other than curtains, drawn as paper
/// pieces. The shapes come from the design's mockups (Design/reference/mockup_shapes.py),
/// which use a 364 × 382 window with the glass at x 26–338, y 25–259. `DesignSpace`
/// maps those numbers onto the real window, so the same drawing fits the app, the
/// widget and the settings thumbnails.
struct DesignSpace {
    /// The glass, in the canvas.
    let window: CGRect

    var sx: CGFloat { window.width / 312 }
    var sy: CGFloat { window.height / 234 }
    /// For line widths, so they thin out in small windows.
    var unit: CGFloat { min(sx, sy) }

    func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        CGPoint(x: window.minX + (x - 26) * sx, y: window.minY + (y - 25) * sy)
    }

    func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> CGRect {
        CGRect(origin: p(x, y), size: CGSize(width: width * sx, height: height * sy))
    }

    func shape(_ points: [(Double, Double)]) -> Path {
        Path { path in
            path.addLines(points.map { p($0.0, $0.1) })
            path.closeSubpath()
        }
    }

    func line(_ from: (Double, Double), _ to: (Double, Double)) -> Path {
        Path { path in
            path.move(to: p(from.0, from.1))
            path.addLine(to: p(to.0, to.1))
        }
    }

    /// A slightly uneven round shape: suns, treetops.
    func blob(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat, count: Int = 14, jitter: CGFloat = 0.06,
              random: inout SeededRandom) -> Path {
        shape((0..<count).map { index in
            let angle = Double(index) / Double(count) * 2 * .pi
            let radius = r * (1 + (random.next() - 0.5) * jitter)
            return (cx + cos(angle) * radius, cy + sin(angle) * radius)
        })
    }
}

extension Color {
    /// Darker (negative `amount`) or lighter (positive), like the design's `shade`.
    func toned(_ amount: Double) -> Color {
        let resolved = resolve(in: EnvironmentValues())
        func mix(_ value: Float) -> Double {
            let v = Double(value)
            return amount < 0 ? v * (1 + amount) : v + (1 - v) * amount
        }
        return Color(red: mix(resolved.red), green: mix(resolved.green), blue: mix(resolved.blue))
    }
}

enum WindowDecor {
    /// A paper piece with its hard shadow; `lift` is how far it sits off what's behind.
    static func paper(_ context: inout GraphicsContext, _ path: Path, _ colour: Color, lift: CGFloat = 0.8,
                      unit: CGFloat = 2.5) {
        let shadow = PaperShadow.offset(lift: lift, unit: unit)
        context.fill(path.offsetBy(dx: shadow.width, dy: shadow.height), with: .color(PaperShadow.colour(lift: lift)))
        context.fill(path, with: .color(colour))
    }

    // MARK: - Outside

    /// The sky, sun or moon, clouds and the scene. Draw it clipped to the glass.
    static func drawOutside(_ context: inout GraphicsContext, view: OutsideView, light: Light, in s: DesignSpace) {
        var random = SeededRandom(seed: 41)
        let skyColour: Color = switch light {
        case .day: .sky
        case .sunset: Color(hex: "#F2CDAA")
        case .night: Color(hex: "#2C3854")
        }
        context.fill(Path(s.window.insetBy(dx: -4, dy: -4)), with: .color(skyColour))
        if light == .sunset {
            context.fill(s.shape([(26, 150), (338, 146), (338, 262), (26, 262)]), with: .color(Color(hex: "#EBAE8C")))
            context.fill(s.shape([(26, 196), (338, 192), (338, 262), (26, 262)]), with: .color(Color(hex: "#E39A7E")))
        }

        // Sun, or moon and stars.
        switch light {
        case .day:
            paper(&context, s.blob(282, 62, 15, random: &random), Color(hex: "#F3D68A"), lift: 0.5)
        case .sunset:
            let y: CGFloat = view == .sea ? 198 : view == .hills ? 205 : 190
            paper(&context, s.blob(250, y, 26, count: 18, random: &random), Color(hex: "#E8834F"), lift: 0.5)
        case .night:
            var moon = Path()
            moon.move(to: s.p(278, 46))
            moon.addCurve(to: s.p(270, 76), control1: s.p(266, 50), control2: s.p(262, 66))
            moon.addCurve(to: s.p(296, 78), control1: s.p(276, 84), control2: s.p(290, 84))
            moon.addCurve(to: s.p(278, 58), control1: s.p(284, 78), control2: s.p(276, 68))
            moon.addCurve(to: s.p(278, 46), control1: s.p(279, 52), control2: s.p(281, 48))
            paper(&context, moon, Color(hex: "#F4ECD6"), lift: 0.5)
            for (x, y) in [(60.0, 48.0), (98, 72), (150, 40), (210, 62), (236, 36), (318, 96), (122, 104)] {
                context.fill(s.shape([(x, y - 4), (x + 1, y - 1), (x + 4, y), (x + 1, y + 1),
                                      (x, y + 4), (x - 1, y + 1), (x - 4, y), (x - 1, y - 1)]),
                             with: .color(Color(hex: "#F4ECD6")))
            }
        }

        // Clouds, on the open views, not at night.
        if [.sky, .hills, .sea].contains(view), light != .night {
            let clouds: [[(Double, Double)]] = [
                [(0, 18), (10, 8), (28, 9), (36, 0), (54, 2), (62, 10), (76, 11), (84, 19)],
                [(0, 12), (8, 5), (22, 6), (30, 0), (44, 4), (50, 12)],
                [(0, 14), (12, 7), (20, 9), (30, 2), (40, 6), (52, 4), (60, 14)],
            ]
            let placed: [(Double, Double, Double, Int)] = [(52, 52, 1.1, 0), (196, 92, 0.9, 2), (120, 138, 0.7, 1)]
            for (cx, cy, scale, index) in placed.prefix(view == .sky ? 3 : 2) {
                let cloud = s.shape(clouds[index].map { (cx + $0.0 * scale, cy + $0.1 * scale) })
                paper(&context, cloud, light == .day ? .cream : Color(hex: "#F7DCC4"), lift: 0.5)
            }
        }

        // Scene colours darken with the light.
        func col(_ hex: String) -> Color {
            let colour = Color(hex: hex)
            return switch light {
            case .day: colour
            case .sunset: colour.toned(-0.08)
            case .night: colour.toned(-0.55)
            }
        }
        let night = light == .night

        switch view {
        case .sky:
            break
        case .rooftops:
            for (x, y, w) in [(26.0, 168.0, 70.0), (92, 150, 56), (150, 176, 48), (196, 140, 62), (260, 162, 80)] {
                paper(&context, s.shape([(x, y), (x + w * 0.5, y - 14), (x + w, y), (x + w, 262), (x, 262)]),
                      col("#B9B2A6"), lift: 0.4)
            }
            let front: [(Double, Double, Double, String)] = [
                (20, 196, 64, "#9C8E80"), (86, 184, 52, "#A8786A"), (140, 204, 70, "#8E8A86"),
                (212, 190, 56, "#9E7F6A"), (270, 200, 76, "#8A8F8C"),
            ]
            for (index, (x, y, w, hex)) in front.enumerated() {
                paper(&context, s.shape([(x, y), (x + w, y - 3), (x + w, 262), (x, 262)]), col(hex), lift: 0.6)
                context.fill(Path(s.rect(x + w * 0.7, y - 16, 7, 16)), with: .color(col(hex).toned(-0.15)))
                for k in 0..<3 {
                    let lit = night && (index + k).isMultiple(of: 2)
                    context.fill(Path(s.rect(x + 8 + Double(k) * 16, y + 12, 8, 11)),
                                 with: .color(lit ? Color(hex: "#F2C76B") : col("#E9E2D2")))
                }
            }
        case .sea:
            for (top, hex) in [(178.0, "#7FA6B5"), (204, "#6A93A4")] {
                let waves = [(26.0, top)] + (1...24).map { (26 + Double($0) * 13, top + ($0.isMultiple(of: 2) ? 0 : 3)) }
                paper(&context, s.shape(waves + [(338, 262), (26, 262)]), col(hex), lift: 0.5)
            }
            paper(&context, s.shape([(228, 186), (268, 186), (262, 194), (234, 194)]), col("#8C6640"), lift: 0.6)
            paper(&context, s.shape([(248, 184), (248, 152), (266, 182)]), night ? Color.cream.toned(-0.55) : .cream, lift: 0.6)
            if night {
                for (from, to) in [((240.0, 214.0), (262.0, 214.0)), ((236, 224), (266, 224)), ((244, 234), (258, 234))] {
                    context.stroke(s.line(from, to), with: .color(Color(hex: "#F4ECD6").opacity(0.6)), lineWidth: 2 * s.unit)
                }
            }
        case .garden:
            context.fill(Path(s.rect(60, 120, 10, 90)), with: .color(col("#7A5A3E")))
            paper(&context, s.blob(66, 112, 40, count: 12, jitter: 0.25, random: &random), col("#6E8A49"), lift: 0.6)
            paper(&context, s.blob(252, 150, 30, count: 12, jitter: 0.25, random: &random), col("#7A9550"), lift: 0.6)
            context.fill(Path(s.rect(248, 170, 8, 40)), with: .color(col("#7A5A3E")))
            let grass = [(26.0, 206.0)] + (1...20).map { (26 + Double($0) * 16, 198 + Double(random.next()) * 8) }
            paper(&context, s.shape(grass + [(338, 262), (26, 262)]), col("#5E7A45"), lift: 0.5)
            for index in 0..<14 {
                let x = 30 + Double(index) * 22
                paper(&context, s.shape([(x, 222), (x + 5, 214), (x + 10, 222), (x + 10, 262), (x, 262)]),
                      col("#EDE4D2"), lift: 0.5)
            }
            context.fill(Path(s.rect(26, 232, 312, 5)), with: .color(col("#EDE4D2")))
        case .hills:
            for (y, hex, amp) in [(170.0, "#9DB07A", 14.0), (196, "#7E9A5C", 10), (222, "#66804A", 8)] {
                let ridge = [(26.0, y)] + (1...26).map {
                    (26 + Double($0) * 12, y - amp * sin(Double($0) / 26 * 2 * .pi * 1.3 + y))
                }
                paper(&context, s.shape(ridge + [(338, 262), (26, 262)]), col(hex), lift: 0.5)
            }
        }

        if night {
            context.fill(Path(s.window.insetBy(dx: -4, dy: -4)), with: .color(Color(hex: "#1B2440").opacity(0.12)))
        }
    }

    // MARK: - Coverings (curtains are drawn by the window itself, so they can billow)

    /// `fill` lays down fabric (plain or printed) on a shape, with its shadow.
    static func drawCovering(_ context: inout GraphicsContext, _ covering: Covering, fabric: Color, in s: DesignSpace,
                             fill: (inout GraphicsContext, Path, CGFloat) -> Void) {
        let dark = fabric.toned(-0.1)
        switch covering {
        case .curtains, .none:
            break
        case .blinds:
            for index in 0..<12 {
                let y = 27 + Double(index) * 7
                fill(&context, s.shape([(24, y), (340, y - 0.4), (340, y + 5.6), (24, y + 6)]), 0.9)
                context.stroke(s.line((24, y + 5.6), (340, y + 5.2)), with: .color(.ink.opacity(0.14)), lineWidth: 0.8 * s.unit)
            }
            paper(&context, s.shape([(22, 110), (342, 109), (342, 115), (22, 116)]), dark, lift: 1)
            context.stroke(s.line((318, 26), (318, 150)), with: .color(dark), lineWidth: 1.2 * s.unit)
            context.fill(Path(s.rect(315, 150, 6, 9)), with: .color(dark))
        case .shutters:
            for (x0, x1) in [(1.0, 20.0), (344, 363)] {
                fill(&context, s.shape([(x0, 14), (x1, 14), (x1, 264), (x0, 264)]), 1.2)
                for k in 0..<24 {
                    let y = 22 + Double(k) * 10
                    context.stroke(s.line((x0 + 3, y), (x1 - 3, y + 3)), with: .color(dark), lineWidth: 2 * s.unit)
                }
            }
        case .cafe:
            context.stroke(s.line((24, 150), (340, 149)), with: .color(.sill.toned(-0.2)), lineWidth: 3 * s.unit)
            fill(&context, s.shape([(26, 151), (180, 151), (180, 226), (160, 232), (140, 226), (120, 232), (100, 226),
                                    (80, 232), (60, 226), (40, 232), (26, 226)]), 1.1)
            fill(&context, s.shape([(186, 151), (338, 151), (338, 226), (318, 232), (298, 226), (278, 232), (258, 226),
                                    (238, 232), (218, 226), (198, 232), (186, 226)]), 1.1)
            for x in stride(from: 40.0, to: 340, by: 22) {
                context.stroke(s.line((x, 153), (x + 1, 224)), with: .color(dark), lineWidth: 2 * s.unit)
            }
        }
    }
}
