import AVFoundation

enum WaveformExtractor {
    static func extractAmplitudes(from url: URL, sampleCount: Int = 80) -> [Float] {
        guard let file = try? AVAudioFile(forReading: url) else { return [] }

        let frameCount = AVAudioFrameCount(file.length)
        guard frameCount > 0,
              let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: frameCount),
              (try? file.read(into: buffer)) != nil,
              let channelData = buffer.floatChannelData
        else { return [] }

        let samples = channelData[0]
        let totalSamples = Int(buffer.frameLength)
        guard totalSamples > 0 else { return [] }

        let samplesPerBucket = max(1, totalSamples / sampleCount)
        var amplitudes: [Float] = []
        amplitudes.reserveCapacity(sampleCount)

        for bucket in 0..<sampleCount {
            let start = bucket * samplesPerBucket
            let end = min(start + samplesPerBucket, totalSamples)
            guard start < end else { break }

            var sum: Float = 0
            for i in start..<end {
                sum += abs(samples[i])
            }
            let average = sum / Float(end - start)
            amplitudes.append(average)
        }

        let peak = amplitudes.max() ?? 1
        guard peak > 0 else { return amplitudes }
        return amplitudes.map { min(1, $0 / peak * 1.6) }
    }
}
