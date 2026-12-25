import FaceToFace
import SwiftUI

struct Question {
    let left: Int
    let right: Int
    let choices: [Int]
    var answer: Int { left * right }

    static let all = [
        Question(left: 7, right: 8, choices: [54, 56, 63, 48]),
        Question(left: 6, right: 9, choices: [54, 45, 56, 63]),
        Question(left: 12, right: 4, choices: [46, 52, 48, 44]),
        Question(left: 9, right: 8, choices: [81, 64, 74, 72]),
        Question(left: 11, right: 6, choices: [66, 60, 72, 55]),
    ]
}

/// Both people see the same question. A wrong answer locks that half until the next one.
struct DuelScreen: View {
    let close: () -> Void
    @State private var round = 0
    @State private var points: [FaceToFaceSeat: Int] = [:]
    @State private var locked: Set<FaceToFaceSeat> = []

    var body: some View {
        FaceToFaceView { seat in
            DuelHalf(
                question: Question.all[round % Question.all.count],
                points: points[seat, default: 0],
                isLocked: locked.contains(seat)
            ) { choice in
                answer(choice, from: seat)
            }
            .background(seat == .near ? Theme.indigo : Theme.amber)
            .foregroundStyle(seat == .near ? .white : Theme.ink)
        } seam: {
            SeamButton(symbol: "xmark", label: "Close", action: close)
        }
    }

    private func answer(_ choice: Int, from seat: FaceToFaceSeat) {
        withAnimation(.snappy) {
            if choice == Question.all[round % Question.all.count].answer {
                points[seat, default: 0] += 1
                next()
            } else if locked.contains(seat.other) {
                next()
            } else {
                locked.insert(seat)
            }
        }
    }

    private func next() {
        locked = []
        round += 1
    }
}

private struct DuelHalf: View {
    let question: Question
    let points: Int
    let isLocked: Bool
    let choose: (Int) -> Void

    var body: some View {
        VStack(spacing: 14) {
            Text(isLocked ? "Not quite. Wait for the next one." : "Points: \(points)")
                .font(.headline)
                .opacity(0.8)
            Text("\(question.left) × \(question.right)")
                .font(.system(size: 72, weight: .heavy, design: .rounded))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            Grid(horizontalSpacing: 12, verticalSpacing: 12) {
                GridRow { choice(0); choice(1) }
                GridRow { choice(2); choice(3) }
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 28)
        .frame(maxWidth: 460)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .disabled(isLocked)
    }

    private func choice(_ index: Int) -> some View {
        Button {
            choose(question.choices[index])
        } label: {
            Text("\(question.choices[index])")
                .font(.title.bold())
                .frame(maxWidth: .infinity, minHeight: 60)
                .background(.primary.opacity(0.14), in: .rect(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .opacity(isLocked ? 0.4 : 1)
    }
}
