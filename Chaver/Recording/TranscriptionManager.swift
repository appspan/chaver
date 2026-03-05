import Speech

enum TranscriptionManager {
    static func requestPermission(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { status in
            DispatchQueue.main.async {
                completion(status == .authorized)
            }
        }
    }

    static func transcribe(fileURL: URL, completion: @escaping (Result<String, Error>) -> Void) {
        guard let recognizer = SFSpeechRecognizer(), recognizer.isAvailable else {
            DispatchQueue.main.async {
                completion(.failure(TranscriptionError.recognizerUnavailable))
            }
            return
        }

        let request = SFSpeechURLRecognitionRequest(url: fileURL)
        request.requiresOnDeviceRecognition = false
        request.shouldReportPartialResults = false

        recognizer.recognitionTask(with: request) { result, error in
            if let error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }
            guard let result, result.isFinal else { return }
            let transcript = result.bestTranscription.formattedString
            DispatchQueue.main.async {
                completion(.success(transcript))
            }
        }
    }
}

enum TranscriptionError: LocalizedError {
    case recognizerUnavailable

    var errorDescription: String? {
        switch self {
        case .recognizerUnavailable:
            return "Speech recognizer is not available on this device."
        }
    }
}
