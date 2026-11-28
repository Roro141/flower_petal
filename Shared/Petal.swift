import SwiftUI

/// The papers a petal can be cut from: the five originals, then the ones picked in three
/// tryouts (a first round, a fall, cosy and cute round, then one to fill each section).
/// Keep the order: new papers go at the end, so older flowers and stand-ins don't change.
enum Paper: String, Codable, CaseIterable, Sendable {
    case dots, gingham, stripe, ditsy, newsprint
    // First tryout.
    case biasPlaid = "bias-plaid", modWaves = "mod-waves", bubbleRings = "bubble-rings", windowpane, madras
    case sunburst, wavyChecker = "wavy-checker", harlequin, basketWeave = "basket-weave", honeycomb, argyle
    // Second tryout: fall, cosy, cute.
    case pumpkinPlaid = "pumpkin-plaid", cozyFlannel = "cozy-flannel", ciderGingham = "cider-gingham"
    case picnicCheck = "picnic-check", camelWindowpane = "camel-windowpane", pastelTartan = "pastel-tartan"
    case tickingStripe = "ticking-stripe", herringbone, tweed, corduroy, cableKnit = "cable-knit"
    case rattanCane = "rattan-cane", quilted
    case harvestRings = "harvest-rings", autumnWaves = "autumn-waves", peachSunburst = "peach-sunburst"
    case hexTiles = "hex-tiles", quatrefoil, autumnHarlequin = "autumn-harlequin", sweaterArgyle = "sweater-argyle"
    // Third tryout: filling each section to full rows of five.
    case navyPolka = "navy-polka", bretonStripe = "breton-stripe", redGingham = "red-gingham"
    case mustardDots = "mustard-dots", seersucker
    case geoTriangles = "geo-triangles", sunsetStripes = "sunset-stripes"
    case boucle, linen

    /// The five papers there were before the tryouts; stand-in flowers use these.
    static let originals: [Paper] = [.dots, .gingham, .stripe, .ditsy, .newsprint]

    /// The paper picker's sections, in order.
    var group: PaperGroup {
        switch self {
        case .dots, .gingham, .stripe, .ditsy, .newsprint, .navyPolka, .bretonStripe, .redGingham, .mustardDots,
             .seersucker:
            .classics
        case .biasPlaid, .windowpane, .madras, .wavyChecker, .pumpkinPlaid, .cozyFlannel, .ciderGingham, .picnicCheck,
             .camelWindowpane, .pastelTartan:
            .plaids
        case .basketWeave, .tickingStripe, .herringbone, .tweed, .corduroy, .cableKnit, .rattanCane, .quilted,
             .boucle, .linen:
            .cosy
        default:
            .retro
        }
    }

    /// Shown and spoken: "bias plaid", "cozy flannel".
    var name: String { rawValue.replacingOccurrences(of: "-", with: " ") }

    /// The paper's ground colour.
    var base: Color {
        switch self {
        case .dots: Color(hex: "#D9574C")
        case .gingham: Color(hex: "#3A6EA5")
        case .stripe: Color(hex: "#A77AA5")
        case .ditsy: Color(hex: "#EDB93F")
        case .newsprint: Color(hex: "#EE8A4E")
        case .biasPlaid: Color(hex: "#EFEACB")
        case .modWaves: Color(hex: "#4E7FA0")
        case .bubbleRings: Color(hex: "#F3B8C8")
        case .windowpane: Color(hex: "#2E3E5C")
        case .madras: Color(hex: "#F4E6C6")
        case .sunburst: Color(hex: "#F6D27A")
        case .wavyChecker: Color(hex: "#F4C9D6")
        case .harlequin: Color(hex: "#C77E8E")
        case .basketWeave: Color(hex: "#B98E62")
        case .honeycomb: Color(hex: "#F2C25A")
        case .argyle: Color(hex: "#2E4A6B")
        case .pumpkinPlaid: Color(hex: "#D9772E")
        case .cozyFlannel: Color(hex: "#B5302E")
        case .ciderGingham: Color(hex: "#8E2F3A")
        case .picnicCheck: Color(hex: "#C8373A")
        case .camelWindowpane: Color(hex: "#C49A6C")
        case .pastelTartan: Color(hex: "#C9B8E0")
        case .tickingStripe: Color(hex: "#F2E6CC")
        case .herringbone: Color(hex: "#8C6E52")
        case .tweed: Color(hex: "#B9A68A")
        case .corduroy: Color(hex: "#B65E34")
        case .cableKnit: Color(hex: "#E6D8BE")
        case .rattanCane: Color(hex: "#D9BE8E")
        case .quilted: Color(hex: "#D6A23A")
        case .harvestRings: Color(hex: "#E6D8BE")
        case .autumnWaves: Color(hex: "#B5502E")
        case .peachSunburst: Color(hex: "#F4C2B0")
        case .hexTiles: Color(hex: "#E8B96A")
        case .quatrefoil: Color(hex: "#6E7B3A")
        case .autumnHarlequin: Color(hex: "#7A2E3A")
        case .sweaterArgyle: Color(hex: "#7A2E3A")
        case .navyPolka: Color(hex: "#2E3E5C")
        case .bretonStripe: Color(hex: "#F4EFE3")
        case .redGingham: Color(hex: "#C8373A")
        case .mustardDots: Color(hex: "#D6A23A")
        case .seersucker: Color(hex: "#9CC1E0")
        case .geoTriangles: Color(hex: "#C26A3A")
        case .sunsetStripes: Color(hex: "#F2AE98")
        case .boucle: Color(hex: "#EFE8DA")
        case .linen: Color(hex: "#E6DCC8")
        }
    }

    /// Reads a stored `pattern`. Spike rows stored a hex colour instead of a
    /// paper name; those map to the paper closest to that colour.
    init(stored: String) {
        let spikeColours = ["#C8473B": Paper.dots, "#4A6FA5": .gingham, "#9C88B8": .stripe,
                            "#E2B53E": .ditsy, "#D9793A": .newsprint]
        self = Paper(rawValue: stored) ?? spikeColours[stored.uppercased()] ?? .dots
    }
}

/// The paper picker's sections. Each fills whole rows of five.
enum PaperGroup: String, CaseIterable, Hashable {
    case classics, plaids, retro, cosy

    var name: String { rawValue }
}

/// One friend's cut petal. `points` is the right half of a single petal,
/// normalized 0–1, from the base [0, 0] on the fold (x = 0) up to the tip near [0, 1].
struct Petal: Codable, Hashable, Identifiable, Sendable {
    let id: Int
    var owner: String
    var pattern: Paper
    var nPetals: Int        // 5–8
    var points: [[Double]]
    var createdAt: Date?
    /// The centre picked when it was planted; older petals without one get the owner's usual centre.
    var centre: FlowerCentre?
}

/// A whole petal: the half-polygon mirrored across the fold, with corners
/// softened a little so it reads as scissor cuts rather than perfect curves.
///
/// Fills its rect with the base at bottom-centre and the tip at the top.
/// x = ±1 reaches the rect's left/right edges.
struct PetalPath: Shape {
    let points: [[Double]]

    /// How far along each edge the corner rounding starts (0 = sharp corners).
    private let softness = 0.18

    func path(in rect: CGRect) -> Path {
        let half = points.compactMap { pair -> CGPoint? in
            guard pair.count == 2 else { return nil }
            return CGPoint(x: pair[0], y: pair[1])
        }
        guard half.count >= 3 else { return Path() }

        // Right half base → tip, then the mirror image tip → base. Points that sit
        // on the fold are shared by both halves, so don't repeat them.
        var mirrored = half.reversed().map { CGPoint(x: -$0.x, y: $0.y) }
        if let last = half.last, last.x == 0 { mirrored.removeFirst() }
        if let first = half.first, first.x == 0, !mirrored.isEmpty { mirrored.removeLast() }

        let polygon = (half + mirrored).map { point in
            CGPoint(
                x: rect.midX + point.x * rect.width / 2,
                y: rect.maxY - point.y * rect.height
            )
        }
        return softenedPolygon(polygon)
    }

    /// Straight edges with each corner softened by a short curve, then given a
    /// hand-cut wobble (see `RoughEdge`). Seeded from the shape, so it never changes.
    private func softenedPolygon(_ vertices: [CGPoint]) -> Path {
        let count = vertices.count
        func lerp(_ a: CGPoint, _ b: CGPoint, _ t: Double) -> CGPoint {
            CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
        }
        // For each corner: where the curve enters (on the incoming edge) and leaves.
        let entries = vertices.indices.map { lerp(vertices[$0], vertices[($0 + count - 1) % count], softness) }
        let exits = vertices.indices.map { lerp(vertices[$0], vertices[($0 + 1) % count], softness) }

        // Trace the outline as points: a few along each corner curve; the straight
        // runs between corners are left to RoughEdge to break up.
        var outline: [CGPoint] = []
        for index in vertices.indices {
            for step in 0...3 {
                let t = Double(step) / 3
                let a = lerp(entries[index], vertices[index], t)
                let b = lerp(vertices[index], exits[index], t)
                outline.append(lerp(a, b, t))
            }
        }
        var random = SeededRandom("\(points)")
        return RoughEdge.path(through: outline, random: &random)
    }
}

extension Petal {
    /// Five hand-made half-petals, for the sample screen and for spike rows with no points.
    static let sampleShapes: [[[Double]]] = [
        // rounded
        [[0, 0], [0.18, 0.08], [0.32, 0.25], [0.38, 0.48], [0.34, 0.7], [0.22, 0.88], [0.08, 0.97], [0, 1]],
        // pointed
        [[0, 0], [0.14, 0.12], [0.26, 0.32], [0.29, 0.52], [0.2, 0.72], [0.09, 0.88], [0, 1]],
        // notched tip
        [[0, 0], [0.16, 0.1], [0.3, 0.3], [0.36, 0.55], [0.34, 0.78], [0.26, 0.96], [0.15, 0.93], [0.07, 0.85], [0, 0.88]],
        // slim
        [[0, 0], [0.07, 0.15], [0.12, 0.4], [0.13, 0.65], [0.09, 0.86], [0, 1]],
        // heart notch
        [[0, 0], [0.2, 0.12], [0.36, 0.34], [0.42, 0.6], [0.37, 0.84], [0.23, 0.95], [0.09, 0.9], [0, 0.78]],
    ]

    /// A sample shape on a random paper, for the spike's "plant a random petal".
    /// `id` is filled in by Supabase on insert.
    static func random(owner: String) -> Petal {
        Petal(
            id: 0,
            owner: owner,
            pattern: Paper.originals.randomElement() ?? .dots,
            nPetals: Int.random(in: 5...8),
            points: sampleShapes.randomElement() ?? sampleShapes[0]
        )
    }

    /// One sample petal per shape, each on a different paper with a different count.
    /// The owner ids are picked so the five samples get five different centres.
    static let samples: [Petal] = sampleShapes.enumerated().map { index, shape in
        Petal(
            id: -(index + 1),
            owner: ["sample-0", "sample-1", "sample-2", "sample-3", "sample-6"][index],
            pattern: Paper.originals[index % Paper.originals.count],
            nPetals: [6, 5, 7, 8, 5][index],
            points: shape
        )
    }
}

extension Petal {
    /// How long a flower stays fresh. If its owner hasn't planted a newer one by
    /// then, it wilts; planting again brings a fresh one. Nothing about this time is
    /// ever shown on screen.
    static let wiltsAfter: TimeInterval = 2 * 24 * 60 * 60

    /// When this flower wilts, if it has been saved (unsaved petals have no date yet).
    var wiltDate: Date? { createdAt?.addingTimeInterval(Self.wiltsAfter) }

    func isWilted(at date: Date) -> Bool {
        guard let wiltDate else { return false }
        return date >= wiltDate
    }
}
