import SwiftUI

/// The papers after the original five, drawn in code. Each is drawn
/// at a 10-point repeat and scaled to the petal (see `PaperFill.scale`), the same way the
/// originals size their print. Shared, so the widget and menu-bar panel draw them too.
struct PaperSketch: Identifiable {
    let name: String
    let draw: (inout GraphicsContext, CGSize) -> Void
    var id: String { name }
}

enum PaperArt {
    static func hex(_ value: String) -> Color { Color(hex: value) }

    static func fill(_ c: inout GraphicsContext, _ size: CGSize, _ colour: String) {
        c.fill(Path(CGRect(origin: .zero, size: size)), with: .color(hex(colour)))
    }

    static func disc(_ c: inout GraphicsContext, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ colour: Color) {
        c.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(colour))
    }

    static func ring(_ c: inout GraphicsContext, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ colour: Color, _ w: CGFloat) {
        c.stroke(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(colour), lineWidth: w)
    }

    static func line(_ c: inout GraphicsContext, _ a: CGPoint, _ b: CGPoint, _ colour: Color, _ w: CGFloat,
                     dash: [CGFloat] = []) {
        var p = Path()
        p.move(to: a)
        p.addLine(to: b)
        c.stroke(p, with: .color(colour), style: StrokeStyle(lineWidth: w, lineCap: .round, dash: dash))
    }

    static func shape(_ points: [CGPoint]) -> Path {
        var p = Path()
        p.addLines(points)
        p.closeSubpath()
        return p
    }

    /// Every other row shifted half a step.
    static func grid(_ size: CGSize, step: CGFloat, rowStep: CGFloat? = nil, stagger: Bool = true,
                     _ body: (CGFloat, CGFloat, Int, Int) -> Void) {
        let dy = rowStep ?? step
        var row = 0
        var y: CGFloat = -dy
        while y < size.height + dy * 2 {
            var col = 0
            var x: CGFloat = (stagger && row % 2 == 1 ? step / 2 : 0) - step
            while x < size.width + step * 2 {
                body(x, y, row, col)
                x += step
                col += 1
            }
            y += dy
            row += 1
        }
    }

    static func flower(_ c: inout GraphicsContext, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat, petals: Int,
                       _ petal: Color, _ centre: Color, turn: Double = 0) {
        for i in 0..<petals {
            let a = Double(i) / Double(petals) * 2 * .pi + turn
            disc(&c, x + cos(a) * r * 0.6, y + sin(a) * r * 0.6, r * 0.45, petal)
        }
        disc(&c, x, y, r * 0.32, centre)
    }

    static func star(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> Path {
        shape((0..<10).map { i in
            let a = Double(i) / 10 * 2 * .pi - .pi / 2
            let rr = i.isMultiple(of: 2) ? r : r * 0.42
            return CGPoint(x: x + cos(a) * rr, y: y + sin(a) * rr)
        })
    }

    /// Woven texture: fine lines across a band, like the threads in a plaid.
    static func threads(_ c: inout GraphicsContext, _ rect: CGRect, vertical: Bool, _ colour: Color) {
        if vertical {
            for x in stride(from: rect.minX, to: rect.maxX, by: 2) {
                line(&c, CGPoint(x: x, y: rect.minY), CGPoint(x: x, y: rect.maxY), colour, 0.5)
            }
        } else {
            for y in stride(from: rect.minY, to: rect.maxY, by: 2) {
                line(&c, CGPoint(x: rect.minX, y: y), CGPoint(x: rect.maxX, y: y), colour, 0.5)
            }
        }
    }

    /// Crossing bands (a plaid), drawn upright; rotate the context first for a bias cut.
    static func plaid(_ c: inout GraphicsContext, span: CGFloat, step: CGFloat,
                      bands: [(offset: CGFloat, width: CGFloat, colour: Color)]) {
        for x in stride(from: -span, to: span, by: step) {
            for band in bands {
                let r = CGRect(x: x + band.offset, y: -span, width: band.width, height: span * 2)
                c.fill(Path(r), with: .color(band.colour))
                threads(&c, r, vertical: false, Color.white.opacity(0.18))
            }
        }
        for y in stride(from: -span, to: span, by: step) {
            for band in bands {
                let r = CGRect(x: -span, y: y + band.offset, width: span * 2, height: band.width)
                c.fill(Path(r), with: .color(band.colour))
                threads(&c, r, vertical: true, Color.white.opacity(0.18))
            }
        }
    }

    static let all: [PaperSketch] = [
        PaperSketch(name: "bias plaid") { c, s in
            fill(&c, s, "#EFEACB")
            c.translateBy(x: s.width / 2, y: s.height / 2)
            c.rotate(by: .degrees(45))
            plaid(&c, span: s.width + s.height, step: 26, bands: [
                (0, 9, hex("#C77E8E").opacity(0.55)), (13, 4, hex("#C9C383").opacity(0.6)),
                (19, 2, hex("#C9C383").opacity(0.6)),
            ])
        },
        PaperSketch(name: "mod waves") { c, s in
            let palette = ["#4E7FA0", "#7FA7A8", "#7E9A4A", "#EADFC2", "#2E4A6B", "#9AA77A", "#C9A24A", "#6E4A6A", "#5F8E9E"]
            let n = 8
            let w = s.width / CGFloat(n)
            func edge(_ j: Int, _ y: CGFloat) -> CGFloat {
                CGFloat(j) * w + sin(y / 15 + Double(j) * 1.4) * w * 0.34
            }
            for i in -1...n {
                var points: [CGPoint] = []
                for y in stride(from: -4.0, through: s.height + 4, by: 2) { points.append(CGPoint(x: edge(i, y), y: y)) }
                for y in stride(from: s.height + 4, through: -4.0, by: -2) { points.append(CGPoint(x: edge(i + 1, y), y: y)) }
                c.fill(shape(points), with: .color(hex(palette[(i + 9) % palette.count])))
            }
            for j in stride(from: 1, to: n, by: 3) {
                var p = Path()
                p.move(to: CGPoint(x: edge(j, -4) + 1.5, y: -4))
                for y in stride(from: -4.0, through: s.height + 4, by: 2) { p.addLine(to: CGPoint(x: edge(j, y) + 1.5, y: y)) }
                c.stroke(p, with: .color(hex("#C9A24A")), lineWidth: 2)
            }
        },
        PaperSketch(name: "bubble rings") { c, s in
            fill(&c, s, "#F3B8C8")
            let palette = ["#E2477A", "#F5A13A", "#8FC96B", "#6FB7E0", "#B07CD6", "#F7E37A", "#FFFFFF", "#F27FA6"]
            var r = SeededRandom(seed: 21)
            for _ in 0..<55 {
                let x = r.next() * s.width, y = r.next() * s.height, size = 3 + r.next() * 10
                var radius = size
                var k = Int(r.next() * 8)
                while radius > 1 {
                    disc(&c, x, y, radius, hex(palette[k % palette.count]))
                    radius -= max(1.4, size * 0.28)
                    k += 3
                }
            }
        },
        PaperSketch(name: "windowpane") { c, s in
            fill(&c, s, "#2E3E5C")
            for x in stride(from: 0.0, to: s.width, by: 22) {
                line(&c, CGPoint(x: x, y: 0), CGPoint(x: x, y: s.height), hex("#D9B25A"), 1.6)
                line(&c, CGPoint(x: x + 4, y: 0), CGPoint(x: x + 4, y: s.height), hex("#C0504A").opacity(0.8), 0.8)
            }
            for y in stride(from: 0.0, to: s.height, by: 22) {
                line(&c, CGPoint(x: 0, y: y), CGPoint(x: s.width, y: y), hex("#D9B25A"), 1.6)
                line(&c, CGPoint(x: 0, y: y + 4), CGPoint(x: s.width, y: y + 4), hex("#C0504A").opacity(0.8), 0.8)
            }
        },
        PaperSketch(name: "madras") { c, s in
            fill(&c, s, "#F4E6C6")
            var r = SeededRandom(seed: 5)
            let palette = ["#E2533F", "#F2B544", "#3E8E7E", "#2E4A8C", "#E77FA0", "#8CBF4A"]
            var x: CGFloat = 0
            while x < s.width + s.height {
                let w = 3 + r.next() * 9, colour = hex(palette[Int(r.next() * 6) % 6]).opacity(0.5)
                c.fill(Path(CGRect(x: x, y: 0, width: w, height: s.height)), with: .color(colour))
                c.fill(Path(CGRect(x: 0, y: x, width: s.width, height: w)), with: .color(colour))
                x += w + 2 + r.next() * 5
            }
        },
        PaperSketch(name: "sunburst") { c, s in
            fill(&c, s, "#F6D27A")
            let centre = CGPoint(x: s.width / 2, y: s.height + 10)
            for i in 0..<24 where i.isMultiple(of: 2) {
                let a0 = Double(i) / 24 * .pi + .pi, a1 = Double(i + 1) / 24 * .pi + .pi
                let far = s.width + s.height
                c.fill(shape([centre, CGPoint(x: centre.x + cos(a0) * far, y: centre.y + sin(a0) * far),
                              CGPoint(x: centre.x + cos(a1) * far, y: centre.y + sin(a1) * far)]),
                       with: .color(hex("#EE9B3E")))
            }
            for (k, colour) in ["#C9502F", "#EE9B3E", "#F6D27A"].enumerated() {
                disc(&c, centre.x, centre.y, 34 - CGFloat(k) * 9, hex(colour))
            }
        },
        PaperSketch(name: "wavy checker") { c, s in
            for y in stride(from: 0.0, to: s.height, by: 3) {
                for x in stride(from: 0.0, to: s.width, by: 3) {
                    let wx = x + sin(y / 9) * 5, wy = y + sin(x / 11) * 5
                    let even = (Int(floor(wx / 14)) + Int(floor(wy / 14))).isMultiple(of: 2)
                    c.fill(Path(CGRect(x: x, y: y, width: 3.2, height: 3.2)), with: .color(hex(even ? "#F4C9D6" : "#F6EEDC")))
                }
            }
        },
        PaperSketch(name: "harlequin") { c, s in
            fill(&c, s, "#F4C9D6")
            grid(s, step: 16, rowStep: 12) { x, y, row, col in
                let d = shape([CGPoint(x: x, y: y - 12), CGPoint(x: x + 8, y: y), CGPoint(x: x, y: y + 12), CGPoint(x: x - 8, y: y)])
                c.fill(d, with: .color(hex((row + col).isMultiple(of: 2) ? "#C77E8E" : "#9AA77A")))
                c.stroke(d, with: .color(.white.opacity(0.8)), style: StrokeStyle(lineWidth: 0.7, dash: [1.5, 1.5]))
            }
        },
        PaperSketch(name: "basket weave") { c, s in
            fill(&c, s, "#B98E62")
            grid(s, step: 16, stagger: false) { x, y, row, col in
                for k in 0..<3 {
                    let rect = (row + col).isMultiple(of: 2)
                        ? CGRect(x: x + 1, y: y + 1 + CGFloat(k) * 5, width: 14, height: 4)
                        : CGRect(x: x + 1 + CGFloat(k) * 5, y: y + 1, width: 4, height: 14)
                    c.fill(Path(rect), with: .color(hex(k == 1 ? "#E2C9A4" : "#D7B98C")))
                }
            }
        },
        PaperSketch(name: "honeycomb") { c, s in
            fill(&c, s, "#F2C25A")
            grid(s, step: 15, rowStep: 13) { x, y, _, _ in
                let hexagon = shape((0..<6).map { i in
                    let a = Double(i) / 6 * 2 * .pi + .pi / 6
                    return CGPoint(x: x + cos(a) * 8, y: y + sin(a) * 8)
                })
                c.stroke(hexagon, with: .color(hex("#C9862A")), lineWidth: 1.4)
                disc(&c, x, y, 2, hex("#FBE3A0").opacity(0.7))
            }
        },
        PaperSketch(name: "argyle") { c, s in
            fill(&c, s, "#2E4A6B")
            grid(s, step: 20, rowStep: 15, stagger: true) { x, y, row, _ in
                let d = shape([CGPoint(x: x, y: y - 15), CGPoint(x: x + 10, y: y), CGPoint(x: x, y: y + 15), CGPoint(x: x - 10, y: y)])
                c.fill(d, with: .color(hex(row.isMultiple(of: 2) ? "#C77E8E" : "#7FA7A8")))
            }
            for x in stride(from: -s.height, to: s.width + s.height, by: 20) {
                line(&c, CGPoint(x: x, y: 0), CGPoint(x: x + s.height * 0.67, y: s.height), hex("#F2E6CC"), 0.7, dash: [2, 2])
                line(&c, CGPoint(x: x, y: 0), CGPoint(x: x - s.height * 0.67, y: s.height), hex("#F2E6CC"), 0.7, dash: [2, 2])
            }
        },
        // Fall, cosy, cute.
        PaperSketch(name: "pumpkin plaid") { c, s in
            fill(&c, s, "#F2E6CC")
            c.translateBy(x: s.width / 2, y: s.height / 2)
            c.rotate(by: .degrees(45))
            plaid(&c, span: s.width + s.height, step: 26, bands: [
                (0, 9, hex("#D9772E").opacity(0.6)), (13, 4, hex("#6B4A2E").opacity(0.45)),
                (19, 2, hex("#6B4A2E").opacity(0.45)),
            ])
        },
        PaperSketch(name: "cozy flannel") { c, s in
            fill(&c, s, "#B5302E")
            plaid(&c, span: s.width + s.height, step: 28, bands: [
                (0, 11, Color.black.opacity(0.42)), (15, 3, Color.black.opacity(0.35)),
                (22, 2, hex("#F2E6CC").opacity(0.6)),
            ])
        },
        PaperSketch(name: "cider gingham") { c, s in
            fill(&c, s, "#F6EEDC")
            plaid(&c, span: s.width + s.height, step: 12, bands: [(0, 6, hex("#8E2F3A").opacity(0.5))])
        },
        PaperSketch(name: "picnic check") { c, s in
            fill(&c, s, "#FFFFFF")
            plaid(&c, span: s.width + s.height, step: 7, bands: [(0, 3.5, hex("#C8373A").opacity(0.55))])
        },
        PaperSketch(name: "camel windowpane") { c, s in
            fill(&c, s, "#C49A6C")
            for x in stride(from: 0.0, to: s.width, by: 22) {
                line(&c, CGPoint(x: x, y: 0), CGPoint(x: x, y: s.height), hex("#7A2E3A"), 1.8)
                line(&c, CGPoint(x: x + 4, y: 0), CGPoint(x: x + 4, y: s.height), hex("#F2E6CC").opacity(0.8), 0.7)
            }
            for y in stride(from: 0.0, to: s.height, by: 22) {
                line(&c, CGPoint(x: 0, y: y), CGPoint(x: s.width, y: y), hex("#7A2E3A"), 1.8)
                line(&c, CGPoint(x: 0, y: y + 4), CGPoint(x: s.width, y: y + 4), hex("#F2E6CC").opacity(0.8), 0.7)
            }
            threads(&c, CGRect(origin: .zero, size: s), vertical: true, Color.black.opacity(0.04))
        },
        PaperSketch(name: "pastel tartan") { c, s in
            fill(&c, s, "#F6F0E6")
            plaid(&c, span: s.width + s.height, step: 24, bands: [
                (0, 8, hex("#C9B8E0").opacity(0.65)), (11, 4, hex("#A9D8C4").opacity(0.6)),
                (18, 2, hex("#F4B6C8").opacity(0.7)),
            ])
        },
        PaperSketch(name: "ticking stripe") { c, s in
            fill(&c, s, "#F2E6CC")
            for x in stride(from: 0.0, to: s.width, by: 16) {
                c.fill(Path(CGRect(x: x, y: 0, width: 4, height: s.height)), with: .color(hex("#6B4A2E").opacity(0.8)))
                c.fill(Path(CGRect(x: x + 6, y: 0, width: 1.2, height: s.height)), with: .color(hex("#6B4A2E").opacity(0.7)))
                c.fill(Path(CGRect(x: x + 8.5, y: 0, width: 1.2, height: s.height)), with: .color(hex("#6B4A2E").opacity(0.7)))
            }
            threads(&c, CGRect(origin: .zero, size: s), vertical: false, Color.black.opacity(0.05))
        },
        PaperSketch(name: "herringbone") { c, s in
            fill(&c, s, "#8C6E52")
            let w: CGFloat = 8
            var col = 0
            for x in stride(from: 0.0, to: s.width + w, by: w) {
                for y in stride(from: -w, to: s.height + w, by: 3) {
                    let up = col.isMultiple(of: 2)
                    line(&c, CGPoint(x: x, y: y + (up ? w * 0.6 : 0)), CGPoint(x: x + w, y: y + (up ? 0 : w * 0.6)),
                         hex(Int(y / 3).isMultiple(of: 2) ? "#C9AE8A" : "#E2CDAE"), 1.4)
                }
                col += 1
            }
        },
        PaperSketch(name: "tweed") { c, s in
            fill(&c, s, "#B9A68A")
            threads(&c, CGRect(origin: .zero, size: s), vertical: true, Color.black.opacity(0.08))
            threads(&c, CGRect(origin: .zero, size: s), vertical: false, Color.white.opacity(0.08))
            var r = SeededRandom(seed: 31)
            let flecks = ["#6B4A2E", "#F2E6CC", "#B5502E", "#6E7B3A", "#D6A23A", "#3E4A6B"]
            for _ in 0..<260 {
                let x = r.next() * s.width, y = r.next() * s.height, a = r.next() * .pi
                line(&c, CGPoint(x: x, y: y), CGPoint(x: x + cos(a) * 2.5, y: y + sin(a) * 2.5),
                     hex(flecks[Int(r.next() * 6) % 6]), 1)
            }
        },
        PaperSketch(name: "corduroy") { c, s in
            fill(&c, s, "#B65E34")
            for x in stride(from: 0.0, to: s.width, by: 5) {
                c.fill(Path(CGRect(x: x, y: 0, width: 3, height: s.height)), with: .color(hex("#C9733F")))
                c.fill(Path(CGRect(x: x + 0.6, y: 0, width: 0.9, height: s.height)), with: .color(hex("#E08F58").opacity(0.7)))
            }
        },
        PaperSketch(name: "cable knit") { c, s in
            fill(&c, s, "#E6D8BE")
            for x in stride(from: 8.0, to: s.width + 16, by: 18) {
                line(&c, CGPoint(x: x - 8, y: 0), CGPoint(x: x - 8, y: s.height), hex("#C9B590"), 2)
                for y in stride(from: -10.0, to: s.height + 10, by: 10) {
                    line(&c, CGPoint(x: x - 4, y: y), CGPoint(x: x + 4, y: y + 10), hex("#BFA982"), 3.4)
                    line(&c, CGPoint(x: x + 4, y: y), CGPoint(x: x - 4, y: y + 10), hex("#F4EADA"), 3.4)
                }
            }
        },
        PaperSketch(name: "rattan cane") { c, s in
            fill(&c, s, "#6B4A2E")
            let strand = hex("#E2C9A0")
            let span = s.width + s.height
            for k in stride(from: -span, to: span, by: 9) {
                line(&c, CGPoint(x: k, y: 0), CGPoint(x: k, y: s.height), strand, 2)
                line(&c, CGPoint(x: 0, y: k), CGPoint(x: s.width, y: k), strand, 2)
                line(&c, CGPoint(x: k, y: 0), CGPoint(x: k + span, y: span), hex("#D3B585"), 1.6)
                line(&c, CGPoint(x: k, y: 0), CGPoint(x: k - span, y: span), hex("#D3B585"), 1.6)
            }
        },
        PaperSketch(name: "quilted") { c, s in
            fill(&c, s, "#D6A23A")
            let span = s.width + s.height
            for k in stride(from: -span, to: span, by: 14) {
                line(&c, CGPoint(x: k, y: 0), CGPoint(x: k + span, y: span), hex("#F6E3B4"), 1, dash: [2.5, 2])
                line(&c, CGPoint(x: k, y: 0), CGPoint(x: k - span, y: span), hex("#F6E3B4"), 1, dash: [2.5, 2])
            }
            grid(s, step: 14 * 1.414, rowStep: 14 * 1.414 / 2) { x, y, _, _ in
                disc(&c, x, y, 1.6, hex("#9C6F1E"))
            }
        },
        PaperSketch(name: "harvest rings") { c, s in
            fill(&c, s, "#E6D8BE")
            let palette = ["#B5502E", "#D6A23A", "#6E7B3A", "#7A2E3A", "#F2E6CC", "#D9772E", "#8C6E52"]
            var r = SeededRandom(seed: 23)
            for _ in 0..<55 {
                let x = r.next() * s.width, y = r.next() * s.height, size = 3 + r.next() * 10
                var radius = size
                var k = Int(r.next() * 7)
                while radius > 1 {
                    disc(&c, x, y, radius, hex(palette[k % palette.count]))
                    radius -= max(1.4, size * 0.28)
                    k += 3
                }
            }
        },
        PaperSketch(name: "autumn waves") { c, s in
            let palette = ["#B5502E", "#D6A23A", "#6E7B3A", "#F2E6CC", "#7A2E3A", "#C49A6C", "#D9772E", "#3E5A3A", "#8C6E52"]
            let n = 8
            let w = s.width / CGFloat(n)
            func edge(_ j: Int, _ y: CGFloat) -> CGFloat {
                CGFloat(j) * w + sin(y / 15 + Double(j) * 1.4) * w * 0.34
            }
            for i in -1...n {
                var points: [CGPoint] = []
                for y in stride(from: -4.0, through: s.height + 4, by: 2) { points.append(CGPoint(x: edge(i, y), y: y)) }
                for y in stride(from: s.height + 4, through: -4.0, by: -2) { points.append(CGPoint(x: edge(i + 1, y), y: y)) }
                c.fill(shape(points), with: .color(hex(palette[(i + 9) % palette.count])))
            }
        },
        PaperSketch(name: "peach sunburst") { c, s in
            fill(&c, s, "#F9DCCB")
            let centre = CGPoint(x: s.width / 2, y: s.height + 10)
            for i in 0..<24 where i.isMultiple(of: 2) {
                let a0 = Double(i) / 24 * .pi + .pi, a1 = Double(i + 1) / 24 * .pi + .pi
                let far = s.width + s.height
                c.fill(shape([centre, CGPoint(x: centre.x + cos(a0) * far, y: centre.y + sin(a0) * far),
                              CGPoint(x: centre.x + cos(a1) * far, y: centre.y + sin(a1) * far)]),
                       with: .color(hex("#F2AE98")))
            }
            for (k, colour) in ["#D9776A", "#F2AE98", "#F9DCCB"].enumerated() {
                disc(&c, centre.x, centre.y, 34 - CGFloat(k) * 9, hex(colour))
            }
        },
        PaperSketch(name: "hex tiles") { c, s in
            fill(&c, s, "#F2E6CC")
            let palette = ["#E8B96A", "#C26A3A", "#9AA77A", "#C77E8E", "#D6A23A"]
            grid(s, step: 15, rowStep: 13) { x, y, row, col in
                let hexagon = shape((0..<6).map { i in
                    let a = Double(i) / 6 * 2 * .pi + .pi / 6
                    return CGPoint(x: x + cos(a) * 7.2, y: y + sin(a) * 7.2)
                })
                c.fill(hexagon, with: .color(hex(palette[(row * 2 + col * 3) % palette.count])))
            }
        },
        PaperSketch(name: "quatrefoil") { c, s in
            fill(&c, s, "#6E7B3A")
            grid(s, step: 16, stagger: false) { x, y, _, _ in
                for (dx, dy) in [(-3.6, 0.0), (3.6, 0), (0, -3.6), (0, 3.6)] {
                    ring(&c, x + dx, y + dy, 3.6, hex("#F2E6CC"), 1.3)
                }
            }
        },
        PaperSketch(name: "autumn harlequin") { c, s in
            fill(&c, s, "#D6A23A")
            let colours = ["#7A2E3A", "#D6A23A", "#6E7B3A"]
            grid(s, step: 16, rowStep: 12) { x, y, row, col in
                let d = shape([CGPoint(x: x, y: y - 12), CGPoint(x: x + 8, y: y), CGPoint(x: x, y: y + 12), CGPoint(x: x - 8, y: y)])
                c.fill(d, with: .color(hex(colours[(row + col) % 3])))
                c.stroke(d, with: .color(hex("#F2E6CC").opacity(0.85)), style: StrokeStyle(lineWidth: 0.7, dash: [1.5, 1.5]))
            }
        },
        PaperSketch(name: "sweater argyle") { c, s in
            fill(&c, s, "#F2E6CC")
            grid(s, step: 20, rowStep: 15, stagger: true) { x, y, row, _ in
                let d = shape([CGPoint(x: x, y: y - 15), CGPoint(x: x + 10, y: y), CGPoint(x: x, y: y + 15), CGPoint(x: x - 10, y: y)])
                c.fill(d, with: .color(hex(row.isMultiple(of: 2) ? "#7A2E3A" : "#6E7B3A")))
            }
            for x in stride(from: -s.height, to: s.width + s.height, by: 20) {
                line(&c, CGPoint(x: x, y: 0), CGPoint(x: x + s.height * 0.67, y: s.height), hex("#D6A23A"), 0.8, dash: [2, 2])
                line(&c, CGPoint(x: x, y: 0), CGPoint(x: x - s.height * 0.67, y: s.height), hex("#D6A23A"), 0.8, dash: [2, 2])
            }
        },
        // Third tryout: filling each section.
        PaperSketch(name: "navy polka") { c, s in
            fill(&c, s, "#2E3E5C")
            grid(s, step: 12) { x, y, _, _ in disc(&c, x, y, 3, hex("#F4EFE3")) }
        },
        PaperSketch(name: "breton stripe") { c, s in
            fill(&c, s, "#F4EFE3")
            for y in stride(from: 0.0, to: s.height, by: 10) {
                c.fill(Path(CGRect(x: 0, y: y, width: s.width, height: 4)), with: .color(hex("#2E3E5C")))
            }
            threads(&c, CGRect(origin: .zero, size: s), vertical: true, Color.black.opacity(0.04))
        },
        PaperSketch(name: "red gingham") { c, s in
            fill(&c, s, "#FFFFFF")
            plaid(&c, span: s.width + s.height, step: 12, bands: [(0, 6, hex("#C8373A").opacity(0.55))])
        },
        PaperSketch(name: "mustard dots") { c, s in
            fill(&c, s, "#D6A23A")
            grid(s, step: 10) { x, y, _, _ in disc(&c, x, y, 2.4, hex("#FBF6EC")) }
        },
        PaperSketch(name: "seersucker") { c, s in
            fill(&c, s, "#FBF8F2")
            for x in stride(from: 0.0, to: s.width, by: 9) {
                c.fill(Path(CGRect(x: x, y: 0, width: 4.5, height: s.height)), with: .color(hex("#9CC1E0")))
                // The pucker: tiny ripples down each stripe.
                for y in stride(from: 0.0, to: s.height, by: 3) {
                    line(&c, CGPoint(x: x, y: y), CGPoint(x: x + 4.5, y: y + 1), Color.white.opacity(0.35), 0.6)
                }
            }
        },
        PaperSketch(name: "geo triangles") { c, s in
            let palette = ["#C26A3A", "#D6A23A", "#F2E6CC", "#6E7B3A", "#7A2E3A"]
            grid(s, step: 14, stagger: false) { x, y, row, col in
                let i = row * 7 + col * 3
                c.fill(shape([CGPoint(x: x, y: y), CGPoint(x: x + 14, y: y), CGPoint(x: x, y: y + 14)]),
                       with: .color(hex(palette[i % 5])))
                c.fill(shape([CGPoint(x: x + 14, y: y), CGPoint(x: x + 14, y: y + 14), CGPoint(x: x, y: y + 14)]),
                       with: .color(hex(palette[(i + 2) % 5])))
            }
        },
        PaperSketch(name: "sunset stripes") { c, s in
            let bands: [(String, CGFloat)] = [("#F9DCCB", 6), ("#F2AE98", 5), ("#E8857A", 4), ("#D9605E", 3),
                                              ("#F2C25A", 5), ("#F6D27A", 6)]
            var y: CGFloat = 0
            var i = 0
            while y < s.height {
                let (colour, h) = bands[i % bands.count]
                c.fill(Path(CGRect(x: 0, y: y, width: s.width, height: h)), with: .color(hex(colour)))
                y += h
                i += 1
            }
        },
        PaperSketch(name: "boucle") { c, s in
            fill(&c, s, "#EFE8DA")
            var r = SeededRandom(seed: 41)
            for _ in 0..<420 {
                ring(&c, r.next() * s.width, r.next() * s.height, 1 + r.next() * 1.2,
                     hex(r.next() > 0.6 ? "#D9CDB8" : "#FBF7EE"), 0.8)
            }
        },
        PaperSketch(name: "linen") { c, s in
            fill(&c, s, "#E6DCC8")
            threads(&c, CGRect(origin: .zero, size: s), vertical: true, hex("#CBBFA6").opacity(0.6))
            threads(&c, CGRect(origin: .zero, size: s), vertical: false, hex("#F4EDE0").opacity(0.6))
            var r = SeededRandom(seed: 43)
            for _ in 0..<26 {
                let y = r.next() * s.height, x = r.next() * s.width
                line(&c, CGPoint(x: x, y: y), CGPoint(x: x + 8 + r.next() * 14, y: y), hex("#BFB196").opacity(0.7), 1)
            }
        },
    ]
}


extension PaperArt {
    private static let byName: [String: PaperSketch] = Dictionary(uniqueKeysWithValues: all.map { ($0.name, $0) })

    /// Whether a paper is drawn here (every paper after the original five should be).
    static func hasDrawing(for paper: Paper) -> Bool { byName[paper.name] != nil }

    /// Draws one of these papers; false for the originals (PaperFill draws those itself).
    static func draw(_ paper: Paper, in context: inout GraphicsContext, size: CGSize, scale: CGFloat) -> Bool {
        guard let sketch = byName[paper.name] else { return false }
        let k = max(scale / 10, 0.2)
        context.scaleBy(x: k, y: k)
        sketch.draw(&context, CGSize(width: size.width / k, height: size.height / k))
        return true
    }
}
