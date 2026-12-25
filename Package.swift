// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FaceToFace",
    platforms: [
        .iOS(.v17),
        // macOS only so `swift test` runs without a simulator; the view is made for iPhone and iPad.
        .macOS(.v14),
    ],
    products: [
        .library(name: "FaceToFace", targets: ["FaceToFace"]),
    ],
    targets: [
        .target(name: "FaceToFace"),
        .testTarget(name: "FaceToFaceTests", dependencies: ["FaceToFace"]),
    ]
)
