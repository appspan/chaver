import Foundation
import Observation

struct ReminderCandidate: Codable, Identifiable {
    let id: UUID
    let task: String
    let fireDate: Date
    let sourceTranscript: String
    let notificationId: String
    let createdAt: Date
}

@Observable
final class ReminderStore {
    private(set) var reminders: [ReminderCandidate] = []

    private let fileURL: URL = {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("reminders.json")
    }()

    init() {
        load()
    }

    func add(_ candidate: ReminderCandidate) {
        reminders.append(candidate)
        reminders.sort { $0.fireDate < $1.fireDate }
        save()
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(reminders)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("ReminderStore: save failed — \(error)")
        }
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            let data = try Data(contentsOf: fileURL)
            reminders = try JSONDecoder().decode([ReminderCandidate].self, from: data)
        } catch {
            print("ReminderStore: load failed — \(error)")
        }
    }
}
