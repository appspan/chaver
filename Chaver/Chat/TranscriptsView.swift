import SwiftUI

struct TranscriptsView: View {
    @Environment(MemoStore.self) private var memoStore

    var body: some View {
        NavigationStack {
            List {
                summaryBar
                ForEach(memoStore.memos) { memo in
                    NavigationLink(destination: MemoDetailView(memo: memo)) {
                        MemoRow(memo: memo)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Transcripts")
        }
    }

    private var summaryBar: some View {
        let totalChars = memoStore.memos.reduce(0) { $0 + $1.transcript.count }
        let totalTokens = totalChars / 4
        return VStack(alignment: .leading, spacing: 2) {
            Text("\(memoStore.memos.count) memo\(memoStore.memos.count == 1 ? "" : "s")")
                .font(.subheadline.bold())
            Text("~\(totalTokens) tokens in context")
                .font(.subheadline)
                .foregroundStyle(totalTokens > 80_000 ? .red : .secondary)
        }
        .padding(.vertical, 6)
    }
}

private struct MemoRow: View {
    let memo: Memo

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Text(memo.timestamp, style: .date)
                Text(memo.timestamp, style: .time)
            }
            Text(preview)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }

    private var preview: String {
        let text = memo.transcript
        guard text.count > 80 else { return text }
        return String(text.prefix(80)) + "..."
    }
}
