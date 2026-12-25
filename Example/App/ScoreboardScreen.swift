import FaceToFace
import SwiftUI

/// Tap your half to score. The small number is the person across from you.
struct ScoreboardScreen: View {
    let close: () -> Void
    @State private var scores: [FaceToFaceSeat: Int]

    init(scores: [Int], close: @escaping () -> Void) {
        self.close = close
        _scores = State(initialValue: [.near: scores[0], .far: scores[1]])
    }

    var body: some View {
        FaceToFaceView { seat in
            ScoreHalf(score: scores[seat, default: 0], theirs: scores[seat.other, default: 0]) { change in
                scores[seat, default: 0] = max(0, scores[seat, default: 0] + change)
            }
            .background(seat == .near ? Theme.coral : Theme.ink)
        } seam: {
            SeamButton(symbol: "xmark", label: "Close", action: close)
        }
        .sensoryFeedback(.impact, trigger: scores)
    }
}

private struct ScoreHalf: View {
    let score: Int
    let theirs: Int
    let change: (Int) -> Void

    var body: some View {
        Button {
            withAnimation(.snappy) { change(1) }
        } label: {
            Text("\(score)")
                .font(.system(size: 190, weight: .heavy, design: .rounded))
                .minimumScaleFactor(0.4)
                .contentTransition(.numericText(value: Double(score)))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Your score, \(score)")
        .accessibilityHint("Adds a point")
        .overlay(alignment: .bottom) {
            HStack {
                Button("Undo", systemImage: "minus") {
                    withAnimation(.snappy) { change(-1) }
                }
                .labelStyle(.iconOnly)
                .font(.title3.bold())
                .frame(width: 48, height: 48)
                .background(.white.opacity(0.18), in: .circle)
                .disabled(score == 0)
                Spacer()
                Text(standing).font(.headline)
                Spacer()
                Color.clear.frame(width: 48, height: 48)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
        .foregroundStyle(.white)
    }

    private var standing: String {
        if score == theirs { return "Even" }
        let gap = abs(score - theirs)
        return score > theirs ? "Ahead by \(gap)" : "Behind by \(gap)"
    }
}
