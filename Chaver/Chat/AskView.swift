import SwiftUI
import AVFoundation

// MARK: - Speech controller

@Observable
private final class SpeechController: NSObject, AVSpeechSynthesizerDelegate {
    nonisolated(unsafe) private let synthesizer = AVSpeechSynthesizer()
    var isSpeaking = false

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String) {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)

        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = 0.45
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        synthesizer.speak(utterance)
        isSpeaking = true
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        isSpeaking = false
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { self.isSpeaking = false }
    }
}

// MARK: - View

struct AskView: View {
    @Environment(MemoStore.self) private var memoStore

    @State private var question = ""
    @State private var answer = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @FocusState private var questionFocused: Bool
    @State private var speech = SpeechController()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TextField("Type your question…", text: $question, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3, reservesSpace: true)
                    .focused($questionFocused)

                Button("Ask") {
                    questionFocused = false
                    speech.stop()
                    Task { await sendQuestion() }
                }
                .buttonStyle(.borderedProminent)
                .disabled(question.trimmingCharacters(in: .whitespaces).isEmpty || isLoading)

                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }

                if !answer.isEmpty {
                    Text(answer)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)

                    Button(speech.isSpeaking ? "Stop" : "Read to me") {
                        if speech.isSpeaking {
                            speech.stop()
                        } else {
                            speech.speak(answer)
                        }
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding()
        }
        .scrollDismissesKeyboard(.interactively)
        .onTapGesture { questionFocused = false }
        .navigationTitle("Ask")
    }

    private func sendQuestion() async {
        errorMessage = nil
        answer = ""
        isLoading = true
        defer { isLoading = false }

        let context = memoStore.allTranscriptsForContext()
        do {
            answer = try await ClaudeClient.ask(question: question, context: context)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
