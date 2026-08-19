import Foundation

actor ClaudeAPIService {
    private let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!
    private var apiKey: String
    private let model: String
    private let maxTokens: Int

    init(apiKey: String = "", model: String = "claude-sonnet-5", maxTokens: Int = 1024) {
        self.apiKey = apiKey
        self.model = model
        self.maxTokens = maxTokens
    }

    func updateApiKey(_ key: String) {
        self.apiKey = key
    }

    func streamMessage(messages: [ClaudeMessage]) -> AsyncThrowingStream<StreamEvent, Error> {
        let currentApiKey = apiKey
        let currentModel = model
        let currentMaxTokens = maxTokens

        return AsyncThrowingStream { continuation in
            Task {
                do {
                    let request = ClaudeRequest(
                        model: currentModel,
                        maxTokens: currentMaxTokens,
                        system: AIToolDefinitions.systemPrompt,
                        messages: messages,
                        tools: AIToolDefinitions.tools,
                        stream: true
                    )

                    let jsonData = try request.toJSONData()

                    var urlRequest = URLRequest(url: self.endpoint)
                    urlRequest.httpMethod = "POST"
                    urlRequest.setValue(currentApiKey, forHTTPHeaderField: "x-api-key")
                    urlRequest.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
                    urlRequest.setValue("application/json", forHTTPHeaderField: "content-type")
                    urlRequest.timeoutInterval = 60
                    urlRequest.httpBody = jsonData

                    let (stream, response) = try await URLSession.shared.bytes(for: urlRequest)

                    guard let httpResponse = response as? HTTPURLResponse else {
                        continuation.finish(throwing: AIServiceError.invalidResponse)
                        return
                    }

                    if httpResponse.statusCode != 200 {
                        var errorBody = ""
                        for try await line in stream.lines {
                            errorBody += line
                        }
                        if let data = errorBody.data(using: .utf8),
                           let errorResp = try? JSONDecoder().decode(ClaudeErrorResponse.self, from: data) {
                            continuation.finish(throwing: AIServiceError.apiError(errorResp.error.message))
                        } else {
                            continuation.finish(throwing: AIServiceError.httpError(httpResponse.statusCode))
                        }
                        return
                    }

                    var eventType = ""
                    for try await line in stream.lines {
                        if line.hasPrefix("event: ") {
                            eventType = String(line.dropFirst(7))
                        } else if line.hasPrefix("data: ") {
                            let data = String(line.dropFirst(6))
                            if let event = self.parseStreamEvent(eventType: eventType, data: data) {
                                continuation.yield(event)
                                if event.type == .messageStop {
                                    break
                                }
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

    func sendMessage(messages: [ClaudeMessage]) async throws -> (String, [ContentBlock]) {
        let request = ClaudeRequest(
            model: model,
            maxTokens: maxTokens,
            system: AIToolDefinitions.systemPrompt,
            messages: messages,
            tools: AIToolDefinitions.tools,
            stream: false
        )

        let jsonData = try request.toJSONData()

        var urlRequest = URLRequest(url: endpoint)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        urlRequest.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        urlRequest.setValue("application/json", forHTTPHeaderField: "content-type")
        urlRequest.timeoutInterval = 60
        urlRequest.httpBody = jsonData

        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIServiceError.invalidResponse
        }

        if httpResponse.statusCode != 200 {
            if let errorResp = try? JSONDecoder().decode(ClaudeErrorResponse.self, from: data) {
                throw AIServiceError.apiError(errorResp.error.message)
            }
            throw AIServiceError.httpError(httpResponse.statusCode)
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let contentArray = json["content"] as? [[String: Any]],
              let stopReason = json["stop_reason"] as? String else {
            throw AIServiceError.invalidResponse
        }

        var blocks: [ContentBlock] = []
        var textContent = ""

        for block in contentArray {
            guard let type = block["type"] as? String else { continue }
            switch type {
            case "text":
                let text = block["text"] as? String ?? ""
                textContent += text
                blocks.append(ContentBlock(type: "text", text: text))
            case "tool_use":
                let id = block["id"] as? String ?? ""
                let name = block["name"] as? String ?? ""
                let input = block["input"] as? [String: Any] ?? [:]
                blocks.append(ContentBlock(type: "tool_use", id: id, name: name, input: input))
            default:
                break
            }
        }

        _ = stopReason
        return (textContent, blocks)
    }

    private nonisolated func parseStreamEvent(eventType: String, data: String) -> StreamEvent? {
        guard let jsonData = data.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] else {
            return nil
        }

        let type = StreamEventType(rawValue: eventType) ?? .unknown

        switch type {
        case .contentBlockStart:
            let index = json["index"] as? Int
            if let cb = json["content_block"] as? [String: Any] {
                let blockType = cb["type"] as? String ?? ""
                let id = cb["id"] as? String
                let name = cb["name"] as? String
                return StreamEvent(
                    type: type,
                    index: index,
                    delta: nil,
                    contentBlock: ParsedContentBlock(type: blockType, id: id, name: name),
                    stopReason: nil
                )
            }
            return StreamEvent(type: type, index: index, delta: nil, contentBlock: nil, stopReason: nil)

        case .contentBlockDelta:
            let index = json["index"] as? Int
            if let deltaDict = json["delta"] as? [String: Any] {
                let deltaType = deltaDict["type"] as? String
                let text = deltaDict["text"] as? String
                let partialJson = deltaDict["partial_json"] as? String
                return StreamEvent(
                    type: type,
                    index: index,
                    delta: StreamDelta(type: deltaType, text: text, partialJson: partialJson, stopReason: nil),
                    contentBlock: nil,
                    stopReason: nil
                )
            }
            return nil

        case .messageDelta:
            if let deltaDict = json["delta"] as? [String: Any] {
                let stopReason = deltaDict["stop_reason"] as? String
                return StreamEvent(
                    type: type,
                    index: nil,
                    delta: StreamDelta(type: nil, text: nil, partialJson: nil, stopReason: stopReason),
                    contentBlock: nil,
                    stopReason: stopReason
                )
            }
            return StreamEvent(type: type, index: nil, delta: nil, contentBlock: nil, stopReason: nil)

        case .contentBlockStop:
            let index = json["index"] as? Int
            return StreamEvent(type: type, index: index, delta: nil, contentBlock: nil, stopReason: nil)

        case .messageStop:
            return StreamEvent(type: type, index: nil, delta: nil, contentBlock: nil, stopReason: nil)

        case .messageStart, .ping:
            return StreamEvent(type: type, index: nil, delta: nil, contentBlock: nil, stopReason: nil)

        case .error:
            return StreamEvent(type: type, index: nil, delta: nil, contentBlock: nil, stopReason: nil)

        case .unknown:
            return nil
        }
    }
}

enum AIServiceError: LocalizedError {
    case noApiKey
    case invalidResponse
    case httpError(Int)
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .noApiKey:
            return "API key not configured. Tap the gear icon to add your Claude API key."
        case .invalidResponse:
            return "Received an invalid response from the API."
        case .httpError(let code):
            return "HTTP error \(code)"
        case .apiError(let message):
            return message
        }
    }
}
