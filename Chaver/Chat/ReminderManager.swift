import Foundation
import UserNotifications

enum ReminderManager {

    // MARK: - Permission

    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, error in
            if let error {
                print("ReminderManager: notification permission error — \(error)")
            }
        }
    }

    // MARK: - Detection

    static func detect(transcript: String) async -> ReminderCandidate? {
        let systemPrompt = """
        You extract tasks and commitments from voice memo transcripts.
        If the transcript contains a clear task or commitment, respond with JSON only:
        {
          "found": true,
          "task": "<short description of the task, max 60 chars>",
          "timing": "today" | "tomorrow" | "specific" | "unanchored",
          "date": "YYYY-MM-DD or null",
          "time": "HH:MM or null"
        }
        If no clear task is found, respond with: {"found": false}
        Respond with JSON only. No explanation, no preamble.
        """

        let body: [String: Any] = [
            "model": Config.claudeModel,
            "max_tokens": 256,
            "system": systemPrompt,
            "messages": [["role": "user", "content": transcript]]
        ]

        guard let httpBody = try? JSONSerialization.data(withJSONObject: body) else { return nil }

        var request = URLRequest(url: URL(string: "https://api.anthropic.com/v1/messages")!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(Config.anthropicAPIKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.httpBody = httpBody

        guard
            let (data, response) = try? await URLSession.shared.data(for: request),
            (response as? HTTPURLResponse)?.statusCode == 200,
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let content = json["content"] as? [[String: Any]],
            let text = content.first?["text"] as? String
        else { return nil }

        return parseDetectionResponse(text, transcript: transcript)
    }

    // MARK: - Scheduling

    static func schedule(_ candidate: ReminderCandidate) async throws {
        let content = UNMutableNotificationContent()
        content.title = "Reminder from Chaver"
        content.body = candidate.task
        content.sound = .default

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: candidate.fireDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: candidate.notificationId, content: content, trigger: trigger)
        try await UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Private helpers

    private struct DetectionResponse: Decodable {
        let found: Bool
        let task: String?
        let timing: String?
        let date: String?
        let time: String?
    }

    private static func parseDetectionResponse(_ text: String, transcript: String) -> ReminderCandidate? {
        // Strip to first { and last } to handle any preamble Claude might add
        guard
            let start = text.firstIndex(of: "{"),
            let end = text.lastIndex(of: "}")
        else { return nil }

        let jsonString = String(text[start...end])
        guard
            let jsonData = jsonString.data(using: .utf8),
            let response = try? JSONDecoder().decode(DetectionResponse.self, from: jsonData),
            response.found,
            let task = response.task,
            let timing = response.timing,
            let fireDate = resolveFireDate(timing: timing, dateStr: response.date, timeStr: response.time)
        else { return nil }

        let notificationId = UUID().uuidString
        return ReminderCandidate(
            id: UUID(),
            task: task,
            fireDate: fireDate,
            sourceTranscript: transcript,
            notificationId: notificationId,
            createdAt: Date()
        )
    }

    private static func resolveFireDate(timing: String, dateStr: String?, timeStr: String?) -> Date? {
        let calendar = Calendar.current
        let now = Date()

        switch timing {
        case "today":
            let nine = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: now)!
            return now < nine
                ? nine
                : calendar.date(bySettingHour: 18, minute: 0, second: 0, of: now)

        case "tomorrow", "unanchored":
            let tomorrow = calendar.date(byAdding: .day, value: 1, to: now)!
            return calendar.date(bySettingHour: 9, minute: 0, second: 0, of: tomorrow)

        case "specific":
            guard let dateStr else { return nil }
            let df = DateFormatter()
            df.dateFormat = "yyyy-MM-dd"
            guard let date = df.date(from: dateStr) else { return nil }
            if let timeStr {
                let parts = timeStr.split(separator: ":").compactMap { Int($0) }
                guard parts.count == 2 else { return nil }
                return calendar.date(bySettingHour: parts[0], minute: parts[1], second: 0, of: date)
            }
            return calendar.date(bySettingHour: 9, minute: 0, second: 0, of: date)

        default:
            return nil
        }
    }
}
