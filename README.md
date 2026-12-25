<p align="center">
  <img src="docs/banner.svg" alt="An unfolded iPhone Duo on a round table, each half turned toward one of two people" width="100%">
</p>

<p align="center">
  <a href="https://github.com/halilozel1903/FaceToFace/actions/workflows/ci.yml"><img src="https://github.com/halilozel1903/FaceToFace/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white" alt="Swift 6">
  <img src="https://img.shields.io/badge/iOS-17%2B-000000?logo=apple" alt="iOS 17+">
  <img src="https://img.shields.io/badge/iPhone%20Duo%20%C2%B7%20iPhone%20%C2%B7%20iPad-supported-0D7376" alt="iPhone Duo, iPhone and iPad">
  <img src="https://img.shields.io/badge/SPM-compatible-brightgreen" alt="Swift Package Manager">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT License"></a>
</p>

**FaceToFace** splits a SwiftUI screen between two people sitting across from each other. Lay the device on the table and each person gets a half, turned so they can read it. On iPhone Duo the halves meet at the fold. On other iPhones and on iPad they meet in the middle.

```swift
FaceToFaceView { seat in
    ScoreCard(player: seat == .near ? home : guest)
}
```

## Screenshots

CI captures these from the example app, Across the Table, on iPhone Duo, iPhone and iPad simulators. The dinner phrases and the scores are demo content.

| iPhone Duo, lying flat | Partially folded |
| :---: | :---: |
| <img src="docs/screenshots/duo-flat.png" alt="Two halves of a phrasebook, English on one side and Italian on the other, each turned toward its reader" width="400"> | <img src="docs/screenshots/duo-folded.png" alt="The same phrasebook with both halves upright and clear of the fold" width="400"> |

| Scoreboard on iPhone Duo | iPhone | iPad |
| :---: | :---: | :---: |
| <img src="docs/screenshots/duo-scoreboard.png" alt="A big score on each half" width="300"> | <img src="docs/screenshots/iphone-duel.png" alt="A multiplication question shown to both players, the far one upside down" width="180"> | <img src="docs/screenshots/ipad-scoreboard.png" alt="The scoreboard on an iPad" width="260"> |

## Features

- **Finds the fold.** On iPhone Duo with iOS 27.1 the halves follow the system's division region, so nothing is cut by the crease.
- **Turns back when folded.** Partially folded, one half stands up and only one side of the table can see it. Both halves then turn upright.
- **Sits people where the screen is long.** Top and bottom in portrait, left and right in landscape.
- **Safe areas that turn too.** Each half gets its own safe area, as the person in that seat sees it.
- **A place for a shared button** on the line between the halves. It hides while the device is folded.
- **Reduce Motion** switches off the turning animation.

## Installation

In Xcode choose File, Add Package Dependencies and enter `https://github.com/halilozel1903/FaceToFace`, or add it to `Package.swift`:

```swift
.package(url: "https://github.com/halilozel1903/FaceToFace", from: "1.0.0")
```

Build with Xcode 27.1 or newer to follow the fold of iPhone Duo. With an older Xcode the package still builds, and the halves always meet in the middle.

## Usage

**A button between the halves**

```swift
FaceToFaceView { seat in
    ChatHalf(language: seat == .near ? mine : theirs)
} seam: {
    Button("Swap", systemImage: "arrow.triangle.2.circlepath", action: swapLanguages)
        .labelStyle(.iconOnly)
}
```

**Two people on the same side**

```swift
FaceToFaceView(facing: .shared, spacing: 12) { seat in
    PlayerPanel(seat: seat)
}
```

**Read the seat deeper in the view tree**

```swift
struct TurnBadge: View {
    @Environment(\.faceToFaceSeat) private var seat
    let turn: FaceToFaceSeat

    var body: some View {
        Text(seat == turn ? "Your turn" : "Wait")
    }
}

turn = turn.other   // pass the turn across the table
```

## API

| API | What it does |
| --- | --- |
| `FaceToFaceView(facing:spacing:seat:)` | Shows `seat` twice, once for each person |
| `FaceToFaceView(facing:spacing:seat:seam:)` | The same with a control on the line between the halves |
| `FaceToFaceSeat` | `.near` (bottom or right), `.far` (top or left) and `other` |
| `FaceToFaceFacing` | `.automatic`, `.opposite` or `.shared` |
| `EnvironmentValues.faceToFaceSeat` | The seat a view is in |
| `EnvironmentValues.isFaceToFace` | Whether the halves are turned toward opposite sides |

## Good to know

- Alerts, sheets and the keyboard belong to the system and always face the near side. Keep text entry on that half.
- The halves share your state. `seat` runs once for each person, so keep what they share outside it.

## Example app

```bash
brew install xcodegen
cd Example && xcodegen generate && open AcrossTheTable.xcodeproj
```

It has a phrasebook for ordering dinner, a scoreboard and a number duel.

## License

MIT, see [LICENSE](LICENSE).
