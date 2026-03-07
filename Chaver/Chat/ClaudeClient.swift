import Foundation

enum ClaudeClient {
    private static let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!

    static func ask(question: String, context: String) async throws -> String {
        let systemPrompt = """
        You are a memory assistant helping an elderly user recall information \
        from their voice recordings. Answer questions using only the \
        information provided below. If you cannot find the answer, \
        say so clearly and briefly. Keep answers conversational and brief, \
        as they will be read aloud to the user.

        --- RECORDINGS ---
        \(context)
        --- END RECORDINGS ---
        """

        let body: [String: Any] = [
            "model": Config.claudeModel,
            "max_tokens": Config.maxTokens,
            "system": systemPrompt,
            "messages": [
                ["role": "user", "content": question]
            ]
        ]

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(Config.anthropicAPIKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ClaudeError.invalidResponse
        }
        guard httpResponse.statusCode == 200 else {
            let body = String(data: data, encoding: .utf8) ?? "(empty)"
            throw ClaudeError.httpError(httpResponse.statusCode, body)
        }

        guard
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
            let content = json["content"] as? [[String: Any]],
            let first = content.first,
            let text = first["text"] as? String
        else {
            throw ClaudeError.unexpectedShape
        }

        return text
    }
}

enum ClaudeError: LocalizedError {
    case invalidResponse
    case httpError(Int, String)
    case unexpectedShape

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid server response."
        case .httpError(let code, let body):
            return "HTTP \(code): \(body)"
        case .unexpectedShape:
            return "Unexpected response format from Claude."
        }
    }
}
