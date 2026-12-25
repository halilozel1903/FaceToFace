import FaceToFace
import SwiftUI

@main
struct AcrossTheTableApp: App {
    var body: some Scene {
        WindowGroup {
            RootView(scene: .current)
        }
    }
}

enum Activity: String, CaseIterable, Identifiable {
    case phrasebook
    case scoreboard
    case duel

    var id: Self { self }

    var title: String {
        switch self {
        case .phrasebook: "Phrasebook"
        case .scoreboard: "Scoreboard"
        case .duel: "Number duel"
        }
    }

    var detail: String {
        switch self {
        case .phrasebook: "Order dinner in Italian. Each of you reads your own language."
        case .scoreboard: "Tap your half to score a point."
        case .duel: "Same question for both. The first right answer wins it."
        }
    }

    var symbol: String {
        switch self {
        case .phrasebook: "bubble.left.and.bubble.right.fill"
        case .scoreboard: "trophy.fill"
        case .duel: "bolt.fill"
        }
    }

    var color: Color {
        switch self {
        case .phrasebook: Theme.teal
        case .scoreboard: Theme.coral
        case .duel: Theme.indigo
        }
    }
}

enum Theme {
    static let ink = Color(red: 0.11, green: 0.12, blue: 0.16)
    static let paper = Color(red: 0.98, green: 0.97, blue: 0.94)
    static let teal = Color(red: 0.05, green: 0.45, blue: 0.46)
    static let coral = Color(red: 0.80, green: 0.29, blue: 0.21)
    static let indigo = Color(red: 0.27, green: 0.26, blue: 0.62)
    static let amber = Color(red: 0.97, green: 0.77, blue: 0.36)
}

struct RootView: View {
    let scene: ScreenshotScene?
    @State private var activity: Activity?

    init(scene: ScreenshotScene?) {
        self.scene = scene
        _activity = State(initialValue: scene?.activity)
    }

    var body: some View {
        Group {
            switch activity {
            case .phrasebook: PhrasebookScreen { activity = nil }
            case .scoreboard: ScoreboardScreen(scores: scene == nil ? [0, 0] : [9, 7]) { activity = nil }
            case .duel: DuelScreen { activity = nil }
            case nil: menu
            }
        }
        .statusBarHidden(activity != nil)
        .persistentSystemOverlays(activity == nil ? .automatic : .hidden)
        .modifier(ScreenshotReady(scene: scene))
    }

    private var menu: some View {
        NavigationStack {
            List(Activity.allCases) { item in
                Button {
                    activity = item
                } label: {
                    Label {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.title).font(.headline)
                            Text(item.detail).font(.subheadline).foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: item.symbol).foregroundStyle(item.color)
                    }
                    .padding(.vertical, 6)
                }
                .foregroundStyle(.primary)
            }
            .navigationTitle("Across the Table")
            .safeAreaInset(edge: .bottom) {
                Text("Pick one, then lay the device flat between you.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding()
            }
        }
    }
}

/// The round button on the line between the two halves.
struct SeamButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.headline)
                .foregroundStyle(Theme.ink)
                .frame(width: 48, height: 48)
                .background(.white, in: .circle)
                .shadow(color: .black.opacity(0.2), radius: 6, y: 2)
        }
        .accessibilityLabel(label)
    }
}
