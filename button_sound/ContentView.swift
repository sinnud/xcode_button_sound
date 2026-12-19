import AVFoundation
import SwiftUI

struct ContentView: View {
    @State private var audioPlayer: AVAudioPlayer?
    @State private var playbackError: String?

    var body: some View {
        VStack(spacing: 16) {
            Button(action: playTone) {
                Label("Play Sound", systemImage: "speaker.wave.2.fill")
                    .font(.title2)
                    .padding()
            }
            .buttonStyle(.borderedProminent)

            if let playbackError {
                Text(playbackError)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
    }

    private func playTone() {
        do {
            #if os(iOS)
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, options: [.mixWithOthers])
            try audioSession.setActive(true)
            #endif

            let player = try AVAudioPlayer(data: makeToneData())
            audioPlayer = player
            guard player.play() else {
                playbackError = "Unable to play sound."
                return
            }
            playbackError = nil
        } catch {
            playbackError = error.localizedDescription
        }
    }

    private func makeToneData() -> Data {
        let sampleRate = 44_100.0
        let sampleCount = 8_820
        let bytesPerSample = MemoryLayout<Int16>.size
        let audioDataSize = sampleCount * bytesPerSample

        var data = Data()
        data.append(contentsOf: "RIFF".utf8)
        appendLittleEndian(UInt32(36 + audioDataSize), to: &data)
        data.append(contentsOf: "WAVEfmt ".utf8)
        appendLittleEndian(UInt32(16), to: &data)
        appendLittleEndian(UInt16(1), to: &data)
        appendLittleEndian(UInt16(1), to: &data)
        appendLittleEndian(UInt32(sampleRate), to: &data)
        appendLittleEndian(UInt32(sampleRate * Double(bytesPerSample)), to: &data)
        appendLittleEndian(UInt16(bytesPerSample), to: &data)
        appendLittleEndian(UInt16(16), to: &data)
        data.append(contentsOf: "data".utf8)
        appendLittleEndian(UInt32(audioDataSize), to: &data)

        for index in 0..<sampleCount {
            let phase = 2 * Double.pi * 660 * Double(index) / sampleRate
            let fadeIn = min(1, Double(index) / 220)
            let fadeOut = min(1, Double(sampleCount - index - 1) / 220)
            let sample = Int16(sin(phase) * min(fadeIn, fadeOut) * 0.35 * Double(Int16.max))
            appendLittleEndian(sample, to: &data)
        }

        return data
    }

    private func appendLittleEndian<Value: FixedWidthInteger>(_ value: Value, to data: inout Data) {
        var littleEndianValue = value.littleEndian
        withUnsafeBytes(of: &littleEndianValue) {
            data.append(contentsOf: $0)
        }
    }
}

#Preview {
    ContentView()
}
