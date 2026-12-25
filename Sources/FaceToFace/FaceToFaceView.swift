import SwiftUI

/// Splits the screen between two people sitting across from each other.
///
/// Each person gets one half, turned so they can read it. On iPhone Duo the halves meet at the fold.
/// On other iPhones and on iPad they meet in the middle.
///
/// ```swift
/// FaceToFaceView { seat in
///     ScoreCard(player: seat == .near ? home : guest)
/// }
/// ```
public struct FaceToFaceView<Seat: View, Seam: View>: View {
    private let facing: FaceToFaceFacing
    private let spacing: CGFloat
    private let seat: (FaceToFaceSeat) -> Seat
    private let seam: Seam

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.layoutDirection) private var layoutDirection

    /// - Parameters:
    ///   - facing: which way the far half is turned.
    ///   - spacing: the gap between the halves while the device lies flat. A partially folded
    ///     device uses the band the system reserves around the fold when that is wider.
    ///   - seat: the content of one half.
    ///   - seam: a small control that sits on the line between the halves, such as a swap button.
    ///     It is hidden while the device is partially folded, since it would sit on the crease.
    public init(
        facing: FaceToFaceFacing = .automatic,
        spacing: CGFloat = 0,
        @ViewBuilder seat: @escaping (FaceToFaceSeat) -> Seat,
        @ViewBuilder seam: () -> Seam
    ) {
        self.facing = facing
        self.spacing = spacing
        self.seat = seat
        self.seam = seam()
    }

    public var body: some View {
        // The outer reader knows the safe area, the inner one the full screen.
        GeometryReader { safeProxy in
            let safeArea = safeProxy.safeAreaInsets
            GeometryReader { proxy in
                let fold = Fold(in: proxy)
                let layout = FaceToFaceLayout(
                    size: proxy.size,
                    safeArea: safeArea,
                    fold: fold,
                    facing: facing,
                    spacing: spacing
                )
                ZStack(alignment: .topLeading) {
                    half(.far, layout.far, isFacing: layout.isFacing)
                    half(.near, layout.near, isFacing: layout.isFacing)
                    if fold?.isActive != true {
                        seam.position(x: layout.seam.midX, y: layout.seam.midY)
                    }
                }
                .animation(reduceMotion ? nil : .smooth, value: layout)
            }
            .ignoresSafeArea()
        }
        // Left and right are places at the table here, so the halves are never mirrored.
        .environment(\.layoutDirection, .leftToRight)
    }

    private func half(_ who: FaceToFaceSeat, _ layout: FaceToFaceLayout.Seat, isFacing: Bool) -> some View {
        SeatContent(insets: layout.insets, direction: layoutDirection) { seat(who) }
            .frame(width: layout.contentSize.width, height: layout.contentSize.height)
            .clipped()
            .contentShape(.rect)
            .rotationEffect(.degrees(Double(layout.quarterTurns) * 90))
            .position(x: layout.frame.midX, y: layout.frame.midY)
            .environment(\.faceToFaceSeat, who)
            .environment(\.isFaceToFace, isFacing)
            .accessibilityElement(children: .contain)
    }
}

extension FaceToFaceView where Seam == EmptyView {
    /// - Parameters:
    ///   - facing: which way the far half is turned.
    ///   - spacing: the gap between the halves while the device lies flat.
    ///   - seat: the content of one half.
    public init(
        facing: FaceToFaceFacing = .automatic,
        spacing: CGFloat = 0,
        @ViewBuilder seat: @escaping (FaceToFaceSeat) -> Seat
    ) {
        self.init(facing: facing, spacing: spacing, seat: seat) { EmptyView() }
    }
}

/// Gives the content of a seat its own safe area and the reading direction of the app.
private struct SeatContent<Content: View>: View {
    let insets: EdgeInsets
    let direction: LayoutDirection
    @ViewBuilder let content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaPadding(
                direction == .leftToRight
                    ? insets
                    : EdgeInsets(top: insets.top, leading: insets.trailing, bottom: insets.bottom, trailing: insets.leading)
            )
            .environment(\.layoutDirection, direction)
    }
}

extension Fold {
    /// The fold of iPhone Duo, or nil on devices and systems without one.
    init?(in proxy: GeometryProxy) {
        #if os(iOS) && canImport(SwiftUI, _version: 8.0.85)
        // The version is the SwiftUI of the iOS 27.1 SDK, the first one with reserved regions.
        guard #available(iOS 27.1, *),
              // Inactive regions tell where the fold is while the device lies flat.
              let region = proxy.reservedRegions(kind: .division, options: [.includeInactive]).first
        else { return nil }
        self.init(frame: region.frame, isActive: region.isActive)
        #else
        return nil
        #endif
    }
}
