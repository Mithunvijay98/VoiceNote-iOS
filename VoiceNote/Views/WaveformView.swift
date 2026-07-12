import SwiftUI

struct WaveformView: View {
    let amplitudes: [Float]
    var progress: CGFloat? = nil
    var barWidth: CGFloat = 3
    var barSpacing: CGFloat = 3

    var body: some View {
        Canvas { context, size in
            let midY = size.height / 2
            let totalBarWidth = barWidth + barSpacing
            let progressX = (progress ?? 0) * size.width

            for (index, amplitude) in amplitudes.enumerated() {
                let x = CGFloat(index) * totalBarWidth
                guard x <= size.width else { continue }

                let barHeight = max(3, CGFloat(amplitude) * size.height)
                let rect = CGRect(
                    x: x,
                    y: midY - barHeight / 2,
                    width: barWidth,
                    height: barHeight
                )
                let path = Path(roundedRect: rect, cornerRadius: barWidth / 2)

                let color: Color
                if let progress {
                    color = x <= progress * size.width ? Theme.accent : Theme.accent.opacity(0.22)
                } else {
                    color = Theme.vuColor(for: amplitude)
                }
                _ = progressX // silence unused warning path when progress is nil
                context.fill(path, with: .color(color))
            }
        }
    }
}
