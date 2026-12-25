import SwiftUI

/// Where the device folds, in the coordinates of the view.
struct Fold: Equatable {
    /// The band around the fold, margins included.
    var frame: CGRect
    /// True while the device is partially folded, false while it lies flat.
    var isActive: Bool

    /// True when the fold runs from left to right, so the seats are above and below it.
    var isHorizontal: Bool { frame.width > frame.height }
}

/// The two seats and the way their content is turned. Pure geometry, so it can be tested anywhere.
struct FaceToFaceLayout: Equatable {
    struct Seat: Equatable {
        /// The half of the screen this seat gets.
        var frame: CGRect
        /// How far the content is turned clockwise, in quarter turns. -1 is one turn to the left.
        var quarterTurns: Int
        /// Safe area insets as the person in this seat sees them.
        var insets: EdgeInsets

        /// The size the content is laid out in before it is turned.
        var contentSize: CGSize {
            quarterTurns.isMultiple(of: 2)
                ? frame.size
                : CGSize(width: frame.height, height: frame.width)
        }
    }

    var near: Seat
    var far: Seat
    /// The gap between the seats.
    var seam: CGRect
    var isFacing: Bool

    init(
        size: CGSize,
        safeArea: EdgeInsets = EdgeInsets(),
        fold: Fold? = nil,
        facing: FaceToFaceFacing = .automatic,
        spacing: CGFloat = 0
    ) {
        let stacked = fold?.isHorizontal ?? (size.height >= size.width)
        let length = stacked ? size.height : size.width

        // The seats meet at the fold. Without one they meet in the middle.
        var start = (length - spacing) / 2
        var end = (length + spacing) / 2
        if let fold {
            let band = stacked ? fold.frame.minY...fold.frame.maxY : fold.frame.minX...fold.frame.maxX
            // A flat screen has no crease to avoid, so only the center line of the fold matters.
            let gap = fold.isActive ? max(band.upperBound - band.lowerBound, spacing) : spacing
            let middle = (band.lowerBound + band.upperBound) / 2
            start = middle - gap / 2
            end = middle + gap / 2
        }
        start = min(max(start, 0), length)
        end = min(max(end, start), length)

        switch facing {
        case .opposite: isFacing = true
        case .shared: isFacing = false
        // Half folded, one of the halves stands up and only one side of the table can see it.
        case .automatic: isFacing = !(fold?.isActive ?? false)
        }

        if stacked {
            let top = CGRect(x: 0, y: 0, width: size.width, height: start)
            let bottom = CGRect(x: 0, y: end, width: size.width, height: length - end)
            seam = CGRect(x: 0, y: start, width: size.width, height: end - start)
            far = Seat(frame: top, quarterTurns: isFacing ? 2 : 0, safeArea: safeArea, touching: [.top, .leading, .trailing])
            near = Seat(frame: bottom, quarterTurns: 0, safeArea: safeArea, touching: [.bottom, .leading, .trailing])
        } else {
            let left = CGRect(x: 0, y: 0, width: start, height: size.height)
            let right = CGRect(x: end, y: 0, width: length - end, height: size.height)
            seam = CGRect(x: start, y: 0, width: end - start, height: size.height)
            far = Seat(frame: left, quarterTurns: isFacing ? 1 : 0, safeArea: safeArea, touching: [.leading, .top, .bottom])
            near = Seat(frame: right, quarterTurns: isFacing ? -1 : 0, safeArea: safeArea, touching: [.trailing, .top, .bottom])
        }
    }
}

extension FaceToFaceLayout.Seat {
    /// - Parameter touching: the edges of the screen this seat reaches. The others border the seam
    ///   and need no inset.
    init(frame: CGRect, quarterTurns: Int, safeArea: EdgeInsets, touching: Edge.Set) {
        // Clockwise from the top, as they are on the screen. The layout is not mirrored.
        let screen: [CGFloat] = [
            touching.contains(.top) ? safeArea.top : 0,
            touching.contains(.trailing) ? safeArea.trailing : 0,
            touching.contains(.bottom) ? safeArea.bottom : 0,
            touching.contains(.leading) ? safeArea.leading : 0,
        ]
        // Turning the content by one quarter puts its top at the screen's trailing edge.
        func edge(_ index: Int) -> CGFloat { screen[(index + quarterTurns + 4) % 4] }
        self.init(
            frame: frame,
            quarterTurns: quarterTurns,
            insets: EdgeInsets(top: edge(0), leading: edge(3), bottom: edge(2), trailing: edge(1))
        )
    }
}
