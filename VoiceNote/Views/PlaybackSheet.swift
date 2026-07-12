import SwiftUI

struct PlaybackSheet: View {
    let recording: Recording

    @StateObject private var player = AudioPlayerService()
    @State private var amplitudes: [Float] = []
    @State private var isDragging = false
    @State private var dragProgress: CGFloat = 0
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                VStack(spacing: 32) {
                    VStack(spacing: 6) {
                        Text(recording.title)
                            .font(.system(.title2, design: .rounded).bold())
                            .foregroundStyle(Theme.textPrimary)
                        Text(recording.createdAt.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption)
                            .foregroundStyle(Theme.textSecondary)
                    }
                    .padding(.top, 12)
                    GeometryReader { geo in
                        WaveformView(
                            amplitudes: amplitudes,
                            progress: isDragging ? dragProgress : currentProgress,
                            barWidth: 3,
                            barSpacing: 3
                        )
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    isDragging = true
                                    dragProgress = min(max(0, value.location.x / geo.size.width), 1)
                                }
                                .onEnded { value in
                                    let clamped = min(max(0, value.location.x / geo.size.width), 1)
                                    player.seek(to: clamped * player.duration)
                                    isDragging = false
                                }
                        )
                    }
                    .frame(height: 80)
                    .padding(.horizontal)
                    HStack {
                        Text(formattedTime(isDragging ? dragProgress * player.duration : player.currentTime))
                        Spacer()
                        Text(formattedTime(player.duration))
                    }
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.horizontal)
                    Button(action: {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        player.togglePlayback()
                    }) {
                        Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .resizable()
                            .foregroundStyle(Theme.accent)
                            .frame(width: 64, height: 64)
                    }
                    .buttonStyle(PressableButtonStyle())
                    Spacer()
                }
            }
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        player.stop()
                        dismiss()
                    }
                    .tint(Theme.accent)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            amplitudes = WaveformExtractor.extractAmplitudes(from: recording.fileURL)
            player.load(url: recording.fileURL, knownDuration: recording.duration)
        }
    }

    private var currentProgress: CGFloat {
        guard player.duration > 0 else { return 0 }
        return CGFloat(player.currentTime / player.duration)
    }

    private func formattedTime(_ time: TimeInterval) -> String {
        guard time.isFinite, !time.isNaN else { return "0:00" }
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
