import Foundation
import Combine

@MainActor
final class RecordViewModel: ObservableObject {
    @Published var amplitudes: [Float] = []
    @Published var isRecording = false
    @Published var elapsedTime: TimeInterval = 0

    let recorder = AudioRecorderService()
    private var cancellables = Set<AnyCancellable>()
    private let maxBars = 50

    init() {
        recorder.$currentAmplitude
            .sink { [weak self] amplitude in
                self?.appendAmplitude(amplitude)
            }
            .store(in: &cancellables)

        recorder.$isRecording
            .assign(to: &$isRecording)

        recorder.$elapsedTime
            .assign(to: &$elapsedTime)
    }

    private func appendAmplitude(_ amplitude: Float) {
        guard recorder.isRecording else { return }
        amplitudes.append(amplitude)
        if amplitudes.count > maxBars {
            amplitudes.removeFirst(amplitudes.count - maxBars)
        }
    }

    func toggleRecording() -> (fileName: String, duration: TimeInterval)? {
        if isRecording {
            let duration = recorder.stopRecording()
            let fileName = recorder.lastRecordedFileName
            amplitudes = []
            if let fileName {
                return (fileName, duration)
            }
            return nil
        } else {
            amplitudes = []
            try? recorder.startRecording()
            return nil
        }
    }
}
