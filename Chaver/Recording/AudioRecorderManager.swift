import AVFoundation
import Observation

@Observable
final class AudioRecorderManager: NSObject {
    var isRecording = false
    var errorMessage: String?

    private var recorder: AVAudioRecorder?

    func startRecording() {
        errorMessage = nil
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default)
            try session.setActive(true)
        } catch {
            errorMessage = "Audio session error: \(error.localizedDescription)"
            return
        }

        let filename = "\(Date().timeIntervalSince1970).m4a"
        guard let url = documentsURL(for: filename) else {
            errorMessage = "Could not resolve Documents directory."
            return
        }

        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVSampleRateKey: 44_100.0,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        do {
            recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder?.delegate = self
            recorder?.record()
            isRecording = true
        } catch {
            errorMessage = "Could not start recording: \(error.localizedDescription)"
        }
    }

    func stopRecording() -> URL? {
        guard let recorder, isRecording else { return nil }
        let fileURL = recorder.url
        recorder.stop()
        self.recorder = nil
        isRecording = false

        do {
            try AVAudioSession.sharedInstance().setActive(false)
        } catch {
            // Non-fatal; we already have the file.
        }

        return fileURL
    }

    private func documentsURL(for filename: String) -> URL? {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)
            .first?
            .appendingPathComponent(filename)
    }
}

extension AudioRecorderManager: AVAudioRecorderDelegate {
    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        DispatchQueue.main.async {
            self.errorMessage = error?.localizedDescription ?? "Encoding error."
            self.isRecording = false
        }
    }
}
