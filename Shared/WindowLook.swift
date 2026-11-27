import SwiftUI

/// How your own window looks: frame, wall and curtain colours, picked in settings.
/// Only on this device (friends see their own windows), saved in the App Group so the
/// widget draws the same window. Views read it with `@AppStorage(..., store: WindowLook.store)`.
enum WindowLook {
    static let store = UserDefaults(suiteName: FlowerStore.appGroup)
    static let frameKey = "windowFrame"
    static let wallKey = "windowWall"
    static let fabricKey = "windowFabric"
    static let coveringKey = "windowCovering"
    static let viewKey = "windowView"
    /// On: the sky goes from day to sunset to night with the clock. Off: always day.
    static let followsClockKey = "windowFollowsClock"
}

/// Everything about how a window looks, all at once: the saved choices, or a preset
/// (the room thumbnails in settings).
struct WindowStyle: Hashable {
    var frame: FrameColour = .natural
    var wall: WallColour = .cream
    var fabric: FabricColour = .cream
    var covering: Covering = .curtains
    var view: OutsideView = .sky
    /// Set for a thumbnail that always shows one light (the "night owl" room).
    var fixedLight: Light?
}

/// What hangs in the window.
enum Covering: String, CaseIterable, Hashable {
    case curtains, blinds, shutters, cafe = "café curtain", none = "nothing"
    var name: String { rawValue }
}

/// What's outside the window. Never from your location: you pick it.
enum OutsideView: String, CaseIterable, Hashable {
    case sky = "open sky", rooftops, sea, garden, hills
    var name: String { rawValue }
}

/// The light outside. With the clock switch on: day from 6 am, sunset from 5 pm,
/// night from 7 pm (on this device's clock, no location).
enum Light: Hashable {
    case day, sunset, night

    static func at(_ date: Date, calendar: Calendar = .current) -> Light {
        switch calendar.component(.hour, from: date) {
        case 6..<17: .day
        case 17..<19: .sunset
        default: .night
        }
    }

    /// The next moments the light changes, within `hours` of `date` (for widget timelines).
    static func changes(after date: Date, within hours: Int = 24, calendar: Calendar = .current) -> [Date] {
        let end = date.addingTimeInterval(TimeInterval(hours) * 3600)
        var result: [Date] = []
        for dayOffset in 0...1 {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: calendar.startOfDay(for: date)) else { continue }
            for hour in [6, 17, 19] {
                if let moment = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day),
                   moment > date, moment <= end {
                    result.append(moment)
                }
            }
        }
        return result.sorted()
    }
}

/// Ready-made rooms: one tap sets the view, covering and all three colours.
struct Room: Identifiable, Hashable {
    let name: String
    let style: WindowStyle
    var id: String { name }

    static let all: [Room] = [
        Room(name: "city flat", style: WindowStyle(frame: .sage, wall: .blush, fabric: .sage, covering: .blinds, view: .rooftops)),
        Room(name: "seaside", style: WindowStyle(frame: .white, wall: .linen, fabric: .slate, covering: .shutters, view: .sea)),
        Room(name: "cottage", style: WindowStyle(frame: .natural, wall: .cream, fabric: .apricot, covering: .cafe, view: .garden)),
        Room(name: "open sky", style: WindowStyle()),
        Room(name: "hillside", style: WindowStyle(frame: .natural, wall: .olive, fabric: .apricot, covering: .curtains, view: .hills)),
        Room(name: "night owl", style: WindowStyle(frame: .navy, wall: .inkBlue, fabric: .navy, covering: .curtains,
                                                   view: .rooftops, fixedLight: .night)),
    ]
}

/// A colour you can pick for part of the window. `name` is shown and spoken.
protocol WindowColour: RawRepresentable<String>, CaseIterable, Hashable where AllCases == [Self] {
    var colour: Color { get }
    /// A printed paper instead of a plain colour (gingham and stripe curtains).
    var pattern: Paper? { get }
}

extension WindowColour {
    var name: String { rawValue.replacingOccurrences(of: "-", with: " ") }
    var pattern: Paper? { nil }
}

enum FrameColour: String, WindowColour {
    case natural, white, sage, navy, cherry

    var colour: Color {
        switch self {
        case .natural: .wood
        case .white: Color(hex: "#F3EFE6")
        case .sage: Color(hex: "#8FA08A")
        case .navy: Color(hex: "#3E4C6B")
        case .cherry: Color(hex: "#8E3B34")
        }
    }
}

enum WallColour: String, WindowColour {
    case cream, blush, olive, inkBlue = "ink-blue", linen

    var colour: Color {
        switch self {
        case .cream: .wall
        case .blush: Color(hex: "#EFD9CF")
        case .olive: Color(hex: "#C9C7A2")
        case .inkBlue: Color(hex: "#C7D0D8")
        case .linen: Color(hex: "#E6E1D3")
        }
    }
}

enum FabricColour: String, WindowColour {
    case cream, sage, apricot, rose, slate, navy, gingham, stripe

    var pattern: Paper? {
        switch self {
        case .gingham: .gingham
        case .stripe: .stripe
        default: nil
        }
    }

    var colour: Color {
        switch self {
        case .cream: .cream
        case .sage: Color(hex: "#B9C4AE")
        case .apricot: Color(hex: "#E8C9A0")
        case .rose: Color(hex: "#D9A5A0")
        case .slate: Color(hex: "#5E7A8C")
        case .navy: Color(hex: "#3E4C6B")
        case .gingham: Paper.gingham.base
        case .stripe: Paper.stripe.base
        }
    }
}

/// The wall behind the window, in your chosen colour.
struct WallFill: View {
    @AppStorage(WindowLook.wallKey, store: WindowLook.store) private var wall: WallColour = .cream

    var body: some View {
        wall.colour
    }
}
