import SwiftUI

struct RecordButton: View {
    let isRecording: Bool
    let action: () -> Void

    @State private var pulse = false

    var body: some View {
        Button(action: {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            action()
        }) {
            ZStack {
                if isRecording {
                    ForEach(0..<2, id: \.self) { i in
                        Circle()
                            .stroke(Theme.accent.opacity(0.35), lineWidth: 1.5)
                            .frame(width: pulse ? 130 : 88, height: pulse ? 130 : 88)
                            .opacity(pulse ? 0 : 1)
                            .animation(
                                .easeOut(duration: 1.4)
                                    .repeatForever(autoreverses: false)
                                    .delay(Double(i) * 0.5),
                                value: pulse
                            )
                    }
                }

                Circle()
                    .fill(Theme.surface)
                    .frame(width: 84, height: 84)
                    .overlay(Circle().stroke(Theme.divider, lineWidth: 1))

                RoundedRectangle(cornerRadius: isRecording ? 6 : 26)
                    .fill(isRecording ? Theme.vuRed : Theme.accent)
                    .frame(width: isRecording ? 24 : 52, height: isRecording ? 24 : 52)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isRecording)
            }
        }
        .buttonStyle(.plain)
        .onAppear { pulse = true }
    }
}
