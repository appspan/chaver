import SwiftUI

struct MemoDetailView: View {
    let memo: Memo

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 6) {
                    Text(memo.timestamp, style: .date)
                        .font(.headline)
                    Text(memo.timestamp, style: .time)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                Text(memo.transcript)
                    .font(.body)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)

                Divider()

                let charCount = memo.transcript.count
                let tokenEstimate = charCount / 4
                HStack {
                    Text("\(charCount) characters")
                    Spacer()
                    Text("~\(tokenEstimate) tokens")
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("Memo")
        .navigationBarTitleDisplayMode(.inline)
    }
}
