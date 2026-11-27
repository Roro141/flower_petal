import SwiftUI
import AVFoundation
#if os(iOS)
import UIKit
#endif

/// Motion and sound choices from settings (on this device only).
enum MotionSettings {
    static let store = WindowLook.store
    /// Gusts lean the flowers and billow the curtains. Always off with Reduce Motion.
    static let windKey = "motionWind"
    static let soundsKey = "motionSounds"
    static let hapticsKey = "motionHaptics"

    static var sounds: Bool { store?.object(forKey: soundsKey) as? Bool ?? false }
    static var haptics: Bool { store?.object(forKey: hapticsKey) as? Bool ?? true }
}

/// Paper sounds and taps for the few moments that have them: a ticket tearing and a
/// gust blowing through. Quiet by default (sounds start off); the ambient audio session
/// means the ring/silent switch and other apps' audio win.
@MainActor
enum Feedback {
    /// A ticket's stub tearing off.
    static func tear() {
        play("tear")
        tap(.light)
    }

    /// A later press on a ticket (no full tear).
    static func tick() {
        tap(.soft)
    }

    /// A gust blowing through the window.
    static func gust() {
        play("rustle")
        tap(.soft)
    }

    private static var players: [String: AVAudioPlayer] = [:]
    private static var sessionIsSet = false

    private static func play(_ name: String) {
        guard MotionSettings.sounds,
              let url = Bundle.main.url(forResource: name, withExtension: "wav") else { return }
        #if os(iOS)
        if !sessionIsSet {
            try? AVAudioSession.sharedInstance().setCategory(.ambient)
            sessionIsSet = true
        }
        #endif
        if players[name] == nil {
            players[name] = try? AVAudioPlayer(contentsOf: url)
            players[name]?.volume = 0.6
            players[name]?.prepareToPlay()
        }
        players[name]?.currentTime = 0
        players[name]?.play()
    }

    private enum Weight { case light, soft }

    private static func tap(_ weight: Weight) {
        guard MotionSettings.haptics else { return }
        #if os(iOS)
        UIImpactFeedbackGenerator(style: weight == .light ? .light : .soft).impactOccurred()
        #endif
    }
}
