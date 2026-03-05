import SwiftUI

struct AskView: View {
    @Environment(MemoStore.self) private var memoStore

    @State private var question = ""
    @State private var answer = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @FocusState private var questionFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TextField("Type your question…", text: $question, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3, reservesSpace: true)
                    .focused($questionFocused)

                Button("Ask") {
                    questionFocused = false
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
