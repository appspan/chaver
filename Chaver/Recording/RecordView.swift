import SwiftUI

struct RecordView: View {
    @Environment(AudioRecorderManager.self) private var audioManager
    @Environment(MemoStore.self) private var memoStore
    @Environment(ReminderStore.self) private var reminderStore

    @State private var statusLabel = "Idle"

    var body: some View {
        VStack(spacing: 32) {
            Text(statusLabel)
                .font(.title2)
                .foregroundStyle(.secondary)

            Button(action: toggleRecording) {
                Text(audioManager.isRecording ? "Stop" : "Record")
                    .font(.largeTitle.bold())
                    .frame(width: 160, height: 160)
                    .background(audioManager.isRecording ? Color.red : Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(Circle())
            }

            if let error = audioManager.errorMessage {
                Text(error)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
        .padding()
        .navigationTitle("Record")
    }

    private func toggleRecording() {
        if audioManager.isRecording {
            stopAndTranscribe()
        } else {
            statusLabel = "Recording..."
            audioManager.startRecording()
        }
    }

    private func stopAndTranscribe() {
        guard let fileURL = audioManager.stopRecording() else {
            statusLabel = "Idle"
            return
        }
        statusLabel = "Transcribing..."

        TranscriptionManager.transcribe(fileURL: fileURL) { result in
            switch result {
            case .success(let transcript):
                memoStore.add(transcript: transcript, audioFileURL: fileURL)
                statusLabel = "Saved"
                Task {
                    if let candidate = await ReminderManager.detect(transcript: transcript) {
                        reminderStore.add(candidate)
                        try? await ReminderManager.schedule(candidate)
                    }
                }
            case .failure(let error):
                audioManager.errorMessage = error.localizedDescription
                statusLabel = "Idle"
            }
        }
    }
}
