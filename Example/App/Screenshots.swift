import SwiftUI

/// Scenes the CI opens for the README screenshots, with `-screenshot <scene>`.
/// A normal launch is unaffected.
enum ScreenshotScene: String {
    case phrasebook, scoreboard, duel

    static var current: ScreenshotScene? {
        UserDefaults.standard.string(forKey: "screenshot").flatMap(ScreenshotScene.init)
    }

    var activity: Activity {
        switch self {
        case .phrasebook: .phrasebook
        case .scoreboard: .scoreboard
        case .duel: .duel
        }
    }
}

/// Writes `tmp/screenshot-ready` once the scene has settled, so the script never captures too early.
struct ScreenshotReady: ViewModifier {
    let scene: ScreenshotScene?

    func body(content: Content) -> some View {
        content.task {
            guard let scene else { return }
            try? await Task.sleep(for: .seconds(2))
            let marker = URL.temporaryDirectory.appending(path: "screenshot-ready")
            try? scene.rawValue.write(to: marker, atomically: true, encoding: .utf8)
        }
    }
}
