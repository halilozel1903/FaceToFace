import SwiftUI
import Testing
@testable import FaceToFace

@Suite("Layout")
struct FaceToFaceLayoutTests {
    private let phone = CGSize(width: 400, height: 800)
    private let duo = CGSize(width: 900, height: 640)
    private let safeArea = EdgeInsets(top: 60, leading: 5, bottom: 30, trailing: 9)

    /// A vertical fold in the middle of an unfolded iPhone Duo held in landscape.
    private func verticalFold(active: Bool) -> Fold {
        Fold(frame: CGRect(x: 430, y: 0, width: 40, height: 640), isActive: active)
    }

    @Test("A tall screen splits into top and bottom, and the far half is upside down")
    func portrait() {
        let layout = FaceToFaceLayout(size: phone)
        #expect(layout.far.frame == CGRect(x: 0, y: 0, width: 400, height: 400))
        #expect(layout.near.frame == CGRect(x: 0, y: 400, width: 400, height: 400))
        #expect(layout.far.quarterTurns == 2)
        #expect(layout.near.quarterTurns == 0)
    }

    @Test("A wide screen seats people left and right, both facing the middle")
    func landscape() {
        let layout = FaceToFaceLayout(size: CGSize(width: 800, height: 400))
        #expect(layout.far.frame == CGRect(x: 0, y: 0, width: 400, height: 400))
        #expect(layout.near.frame == CGRect(x: 400, y: 0, width: 400, height: 400))
        #expect(layout.far.quarterTurns == 1)
        #expect(layout.near.quarterTurns == -1)
    }

    @Test("Turned content is laid out with its sides swapped")
    func contentSize() {
        let layout = FaceToFaceLayout(size: CGSize(width: 1000, height: 400))
        #expect(layout.near.contentSize == CGSize(width: 400, height: 500))
        let upright = FaceToFaceLayout(size: CGSize(width: 1000, height: 400), facing: .shared)
        #expect(upright.near.contentSize == CGSize(width: 500, height: 400))
    }

    @Test("A flat fold decides the axis but takes no space")
    func flatFold() {
        let layout = FaceToFaceLayout(size: duo, fold: verticalFold(active: false))
        #expect(layout.far.frame.maxX == 450)
        #expect(layout.near.frame.minX == 450)
        #expect(layout.isFacing)
    }

    @Test("Half folded, the halves clear the crease and both turn upright")
    func activeFold() {
        let layout = FaceToFaceLayout(size: duo, fold: verticalFold(active: true))
        #expect(layout.far.frame.maxX == 430)
        #expect(layout.near.frame.minX == 470)
        #expect(!layout.isFacing)
        #expect(layout.far.quarterTurns == 0)
        #expect(layout.near.quarterTurns == 0)
    }

    @Test("A horizontal fold wins over the shape of the screen")
    func foldBeatsAspectRatio() {
        let fold = Fold(frame: CGRect(x: 0, y: 300, width: 900, height: 40), isActive: false)
        let layout = FaceToFaceLayout(size: duo, fold: fold)
        #expect(layout.far.frame.maxY == 320)
        #expect(layout.far.quarterTurns == 2)
    }

    @Test("Facing can be forced either way")
    func forcedFacing() {
        let folded = FaceToFaceLayout(size: duo, fold: verticalFold(active: true), facing: .opposite)
        #expect(folded.isFacing)
        let flat = FaceToFaceLayout(size: phone, facing: .shared)
        #expect(!flat.isFacing)
        #expect(flat.far.quarterTurns == 0)
    }

    @Test("Spacing opens a seam in the middle, and a wider crease wins")
    func spacing() {
        let layout = FaceToFaceLayout(size: phone, spacing: 20)
        #expect(layout.seam == CGRect(x: 0, y: 390, width: 400, height: 20))
        let folded = FaceToFaceLayout(size: duo, fold: verticalFold(active: true), spacing: 20)
        #expect(folded.seam.width == 40)
    }

    @Test("The upside-down half gets the screen's top inset at its own bottom")
    func insetsPortrait() {
        let layout = FaceToFaceLayout(size: phone, safeArea: safeArea)
        #expect(layout.far.insets == EdgeInsets(top: 0, leading: 9, bottom: 60, trailing: 5))
        #expect(layout.near.insets == EdgeInsets(top: 0, leading: 5, bottom: 30, trailing: 9))
    }

    @Test("Quarter turns rotate the insets with the content")
    func insetsLandscape() {
        let layout = FaceToFaceLayout(size: CGSize(width: 800, height: 400), safeArea: safeArea)
        // Turned clockwise: the content's bottom is the screen's left edge.
        #expect(layout.far.insets == EdgeInsets(top: 0, leading: 60, bottom: 5, trailing: 30))
        // Turned counterclockwise: the content's bottom is the screen's right edge.
        #expect(layout.near.insets == EdgeInsets(top: 0, leading: 30, bottom: 9, trailing: 60))
    }

    @Test("A fold outside the view never produces negative sizes")
    func foldOutside() {
        let fold = Fold(frame: CGRect(x: -80, y: 0, width: 40, height: 640), isActive: true)
        let layout = FaceToFaceLayout(size: duo, fold: fold)
        #expect(layout.far.frame.width == 0)
        #expect(layout.near.frame.width == 900)
    }

    @Test("Seats know who sits across")
    func otherSeat() {
        #expect(FaceToFaceSeat.near.other == .far)
        #expect(FaceToFaceSeat.far.other == .near)
    }
}
