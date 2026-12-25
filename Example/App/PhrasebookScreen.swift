import FaceToFace
import SwiftUI

struct Phrase: Identifiable, Equatable {
    let english: String
    let italian: String
    var id: String { english }

    static let guest = [
        Phrase(english: "What do you recommend?", italian: "Che cosa ci consiglia?"),
        Phrase(english: "A table for two, please.", italian: "Un tavolo per due, per favore."),
        Phrase(english: "Could we have the bill?", italian: "Possiamo avere il conto?"),
    ]

    static let waiter = [
        Phrase(english: "The fish is very fresh today.", italian: "Oggi il pesce è freschissimo."),
        Phrase(english: "Of course, this way.", italian: "Certo, da questa parte."),
        Phrase(english: "It's coming right away.", italian: "Arriva subito."),
    ]
}

/// The guest reads English, the waiter reads Italian. Tapping a phrase shows it across the table.
struct PhrasebookScreen: View {
    let close: () -> Void
    @State private var guestSays = Phrase.guest[0]
    @State private var waiterSays = Phrase.waiter[0]

    var body: some View {
        FaceToFaceView { seat in
            let isGuest = seat == .near
            PhraseHalf(
                heading: isGuest ? "The waiter says" : "Il cliente dice",
                message: isGuest ? waiterSays.english : guestSays.italian,
                prompt: isGuest ? "Your answer" : "La sua risposta",
                phrases: isGuest ? Phrase.guest : Phrase.waiter,
                text: { isGuest ? $0.english : $0.italian },
                selected: isGuest ? guestSays : waiterSays
            ) { phrase in
                if isGuest { guestSays = phrase } else { waiterSays = phrase }
            }
            .foregroundStyle(isGuest ? Theme.ink : .white)
            .background(isGuest ? Theme.paper : Theme.teal)
        } seam: {
            SeamButton(symbol: "xmark", label: "Close", action: close)
        }
    }
}

private struct PhraseHalf: View {
    let heading: String
    let message: String
    let prompt: String
    let phrases: [Phrase]
    let text: (Phrase) -> String
    let selected: Phrase
    let say: (Phrase) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(heading).font(.subheadline).opacity(0.75)
            Text(message)
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.6)
                .lineLimit(3)
                .contentTransition(.opacity)
            Spacer(minLength: 8)
            Text(prompt).font(.subheadline).opacity(0.75)
            ForEach(phrases) { phrase in
                Button {
                    withAnimation(.snappy) { say(phrase) }
                } label: {
                    HStack {
                        Text(text(phrase)).font(.body.weight(.medium)).lineLimit(1).minimumScaleFactor(0.8)
                        Spacer()
                        if phrase == selected { Image(systemName: "checkmark") }
                    }
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(.primary.opacity(phrase == selected ? 0.18 : 0.08), in: .rect(cornerRadius: 14))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 28)
        .padding(.bottom, 12)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
