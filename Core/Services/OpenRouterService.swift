import Foundation

// MARK: - OpenRouter Service
@MainActor
class OpenRouterService: ObservableObject {
    static let shared = OpenRouterService()

    private let baseURL = "https://openrouter.ai/api/v1"
    private let model = "google/gemini-2.0-flash-001"

    // API Key should be stored securely in production
    private var apiKey: String {
        // In production, use Keychain or environment variable
        ProcessInfo.processInfo.environment["OPENROUTER_API_KEY"] ?? ""
    }

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }()

    // MARK: - Conversation Streaming
    func streamConversation(
        userMessage: String,
        context: ConversationContext
    ) async throws -> AsyncThrowingStream<String, Error> {
        let messages = buildMessages(userMessage: userMessage, context: context)

        let request = ChatCompletionRequest(
            model: model,
            messages: messages,
            stream: true,
            temperature: 0.7,
            maxTokens: 500
        )

        return AsyncThrowingStream { continuation in
            Task {
                do {
                    let urlRequest = try self.buildRequest(for: request)

                    let (bytes, response) = try await URLSession.shared.bytes(for: urlRequest)

                    guard let httpResponse = response as? HTTPURLResponse else {
                        throw OpenRouterError.invalidResponse
                    }

                    guard httpResponse.statusCode == 200 else {
                        throw OpenRouterError.httpError(httpResponse.statusCode)
                    }

                    for try await line in bytes.lines {
                        if line.hasPrefix("data: ") {
                            let jsonString = String(line.dropFirst(6))

                            if jsonString == "[DONE]" {
                                continuation.finish()
                                return
                            }

                            if let data = jsonString.data(using: .utf8),
                               let chunk = try? self.decoder.decode(StreamChunk.self, from: data),
                               let content = chunk.choices.first?.delta.content {
                                continuation.yield(content)
                            }
                        }
                    }

                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    // MARK: - Single Conversation Response
    func sendMessage(
        userMessage: String,
        context: ConversationContext
    ) async throws -> TutorResponse {
        let messages = buildMessages(userMessage: userMessage, context: context)

        let systemPrompt = """
        \(context.systemPrompt)

        Respond in JSON format with this structure:
        {
            "message": "Your response in \(context.language.displayName)",
            "translation": "English translation if needed for this level",
            "corrections": [{"original": "...", "corrected": "...", "explanation": "..."}],
            "suggestedFlashcards": [{"word": "...", "translation": "...", "exampleSentence": "..."}],
            "pronunciationTip": "Optional tip",
            "encouragement": "Optional encouragement"
        }
        """

        var messagesWithSystem = [ChatMessage(role: "system", content: systemPrompt)]
        messagesWithSystem.append(contentsOf: messages)

        let request = ChatCompletionRequest(
            model: model,
            messages: messagesWithSystem,
            stream: false,
            temperature: 0.7,
            maxTokens: 800,
            responseFormat: ResponseFormat(type: "json_object")
        )

        let urlRequest = try buildRequest(for: request)
        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw OpenRouterError.invalidResponse
        }

        let completion = try decoder.decode(ChatCompletion.self, from: data)

        guard let content = completion.choices.first?.message.content,
              let jsonData = content.data(using: .utf8) else {
            throw OpenRouterError.noContent
        }

        return try decoder.decode(TutorResponse.self, from: jsonData)
    }

    // MARK: - Pronunciation Analysis
    func analyzePronunciation(
        spokenText: String,
        expectedText: String,
        language: Language
    ) async throws -> PronunciationFeedback {
        let prompt = """
        Analyze the pronunciation accuracy. The user said: "\(spokenText)"
        The expected text was: "\(expectedText)"
        Language: \(language.displayName)

        Respond in JSON format:
        {
            "score": <0-100>,
            "overallFeedback": "Overall feedback message",
            "wordFeedback": [
                {
                    "word": "word",
                    "score": <0-100>,
                    "feedback": "specific feedback",
                    "suggestion": "how to improve"
                }
            ]
        }
        """

        let request = ChatCompletionRequest(
            model: model,
            messages: [ChatMessage(role: "user", content: prompt)],
            stream: false,
            temperature: 0.3,
            maxTokens: 500,
            responseFormat: ResponseFormat(type: "json_object")
        )

        let urlRequest = try buildRequest(for: request)
        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw OpenRouterError.invalidResponse
        }

        let completion = try decoder.decode(ChatCompletion.self, from: data)

        guard let content = completion.choices.first?.message.content,
              let jsonData = content.data(using: .utf8) else {
            throw OpenRouterError.noContent
        }

        return try decoder.decode(PronunciationFeedback.self, from: jsonData)
    }

    // MARK: - Level Assessment
    func assessLevel(
        responses: [(question: String, answer: String)],
        language: Language
    ) async throws -> CEFRLevel {
        let prompt = """
        Based on the following quiz responses, determine the user's CEFR level for \(language.displayName).

        Responses:
        \(responses.enumerated().map { "Q\($0.offset + 1): \($0.element.question)\nA: \($0.element.answer)" }.joined(separator: "\n\n"))

        Respond with only one of: A1, A2, B1, B2, C1, C2
        """

        let request = ChatCompletionRequest(
            model: model,
            messages: [ChatMessage(role: "user", content: prompt)],
            stream: false,
            temperature: 0.1,
            maxTokens: 10
        )

        let urlRequest = try buildRequest(for: request)
        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw OpenRouterError.invalidResponse
        }

        let completion = try decoder.decode(ChatCompletion.self, from: data)

        guard let content = completion.choices.first?.message.content?.trimmingCharacters(in: .whitespacesAndNewlines) else {
            throw OpenRouterError.noContent
        }

        return CEFRLevel(rawValue: content) ?? .a1
    }

    // MARK: - Private Helpers
    private func buildMessages(userMessage: String, context: ConversationContext) -> [ChatMessage] {
        var messages: [ChatMessage] = [
            ChatMessage(role: "system", content: context.systemPrompt)
        ]

        // Add previous messages for context
        for msg in context.previousMessages.suffix(10) {
            let role = msg.role == .user ? "user" : "assistant"
            messages.append(ChatMessage(role: role, content: msg.content))
        }

        // Add current user message
        messages.append(ChatMessage(role: "user", content: userMessage))

        return messages
    }

    private func buildRequest(for body: ChatCompletionRequest) throws -> URLRequest {
        guard let url = URL(string: "\(baseURL)/chat/completions") else {
            throw OpenRouterError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("LingoPal/1.0", forHTTPHeaderField: "HTTP-Referer")
        request.setValue("LingoPal Language Learning", forHTTPHeaderField: "X-Title")

        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        request.httpBody = try encoder.encode(body)

        return request
    }
}

// MARK: - Request/Response Models
struct ChatCompletionRequest: Encodable {
    let model: String
    let messages: [ChatMessage]
    let stream: Bool
    let temperature: Double
    let maxTokens: Int
    let responseFormat: ResponseFormat?

    init(
        model: String,
        messages: [ChatMessage],
        stream: Bool,
        temperature: Double,
        maxTokens: Int,
        responseFormat: ResponseFormat? = nil
    ) {
        self.model = model
        self.messages = messages
        self.stream = stream
        self.temperature = temperature
        self.maxTokens = maxTokens
        self.responseFormat = responseFormat
    }
}

struct ChatMessage: Codable {
    let role: String
    let content: String
}

struct ResponseFormat: Codable {
    let type: String
}

struct ChatCompletion: Decodable {
    let choices: [CompletionChoice]
}

struct CompletionChoice: Decodable {
    let message: CompletionMessage
}

struct CompletionMessage: Decodable {
    let content: String?
}

struct StreamChunk: Decodable {
    let choices: [StreamChoice]
}

struct StreamChoice: Decodable {
    let delta: StreamDelta
}

struct StreamDelta: Decodable {
    let content: String?
}

// MARK: - Errors
enum OpenRouterError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(Int)
    case noContent
    case decodingError

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .httpError(let code):
            return "HTTP error: \(code)"
        case .noContent:
            return "No content in response"
        case .decodingError:
            return "Failed to decode response"
        }
    }
}
