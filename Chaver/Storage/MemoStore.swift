import Foundation
import Observation

struct Memo: Codable, Identifiable {
    let id: UUID
    let timestamp: Date
    let transcript: String
    let audioFilename: String
}

@Observable
final class MemoStore {
    private(set) var memos: [Memo] = []

    private let fileURL: URL = {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("memos.json")
    }()

    init() {
        load()
    }

    func add(transcript: String, audioFileURL: URL) {
        let memo = Memo(
            id: UUID(),
            timestamp: Date(),
            transcript: transcript,
            audioFilename: audioFileURL.lastPathComponent
        )
        memos.insert(memo, at: 0)
        save()
    }

    func allTranscriptsForContext() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short

        return memos.map { memo in
            "[\(formatter.string(from: memo.timestamp))]: \(memo.transcript)"
        }.joined(separator: "\n")
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(memos)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("MemoStore: save failed — \(error)")
        }
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            let data = try Data(contentsOf: fileURL)
            memos = try JSONDecoder().decode([Memo].self, from: data)
        } catch {
            print("MemoStore: load failed — \(error)")
        }
    }
}
