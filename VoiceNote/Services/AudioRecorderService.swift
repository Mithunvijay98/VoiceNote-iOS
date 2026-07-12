import Foundation
import AVFoundation
import Combine

@MainActor
final class AudioRecorderService: NSObject, ObservableObject {

    @Published private(set) var isRecording = false
    @Published private(set) var currentAmplitude: Float = 0.0   // normalized 0...1
    @Published private(set) var elapsedTime: TimeInterval = 0

    private var audioRecorder: AVAudioRecorder?
    private var meterTimer: Timer?
    private var startTime: Date?
    private(set) var lastRecordedFileName: String?
    
    override init() {
        super.init()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleInterruption),
            name: AVAudioSession.interruptionNotification,
            object: nil
        )
    }

    @objc private func handleInterruption(_ notification: Notification) {
        guard let info = notification.userInfo,
                let typeValue = info[AVAudioSessionInterruptionTypeKey] as? UInt,
                let type = AVAudioSession.InterruptionType(rawValue: typeValue)
        else { return }

        Task { @MainActor in
            switch type {
            case .began:
                if isRecording {
                    stopMetering()
                }
            case .ended:
                break
            @unknown default:
                break
            }
        }
    }

    func requestPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    func startRecording() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try session.setActive(true)

        let fileName = "\(UUID().uuidString).m4a"
        let url = FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(fileName)

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        let recorder = try AVAudioRecorder(url: url, settings: settings)
        recorder.isMeteringEnabled = true
        recorder.delegate = self
        recorder.record()

        self.audioRecorder = recorder
        self.lastRecordedFileName = fileName
        self.startTime = .now
        self.isRecording = true
        self.elapsedTime = 0

        startMetering()
    }

    func stopRecording() -> TimeInterval {
        audioRecorder?.stop()
        stopMetering()
        isRecording = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

        guard let url = audioRecorder?.url, let file = try? AVAudioFile(forReading: url) else {
            return elapsedTime
        }
        return Double(file.length) / file.fileFormat.sampleRate
    }

    func cancelRecording() {
        audioRecorder?.stop()
        if let name = lastRecordedFileName {
            let url = FileManager.default
                .urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent(name)
            try? FileManager.default.removeItem(at: url)
        }
        stopMetering()
        isRecording = false
    }


    private func startMetering() {
        meterTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    private func stopMetering() {
        meterTimer?.invalidate()
        meterTimer = nil
        currentAmplitude = 0
    }

    private func tick() {
        guard let recorder = audioRecorder, let startTime else { return }
        recorder.updateMeters()

        let db = recorder.averagePower(forChannel: 0)
        currentAmplitude = normalize(db: db)
        elapsedTime = Date.now.timeIntervalSince(startTime)
    }

    private func normalize(db: Float) -> Float {
        let minDb: Float = -60
        if db < minDb { return 0 }
        if db >= 0 { return 1 }
        return (db - minDb) / (0 - minDb)
    }
}

extension AudioRecorderService: AVAudioRecorderDelegate {
    nonisolated func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        
    }
}
