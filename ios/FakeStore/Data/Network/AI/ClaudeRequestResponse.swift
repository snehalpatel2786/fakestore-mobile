import Foundation

struct ClaudeRequest: Encodable {
    let model: String
    let maxTokens: Int
    let system: String
    let messages: [ClaudeMessage]
    let tools: [[String: Any]]
    let stream: Bool

    enum CodingKeys: String, CodingKey {
        case model
        case maxTokens = "max_tokens"
        case system
        case messages
        case tools
        case stream
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(model, forKey: .model)
        try container.encode(maxTokens, forKey: .maxTokens)
        try container.encode(system, forKey: .system)
        try container.encode(messages, forKey: .messages)
        try container.encode(stream, forKey: .stream)
    }

    func toJSONData() throws -> Data {
        var dict: [String: Any] = [
            "model": model,
            "max_tokens": maxTokens,
            "system": system,
            "stream": stream,
            "tools": tools
        ]
        dict["messages"] = messages.map { $0.toDictionary() }
        return try JSONSerialization.data(withJSONObject: dict)
    }
}

struct ClaudeMessage: Codable {
    let role: String
    let content: ClaudeMessageContent

    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = ["role": role]
        switch content {
        case .text(let text):
            dict["content"] = text
        case .blocks(let blocks):
            dict["content"] = blocks.map { $0.toDictionary() }
        }
        return dict
    }
}

enum ClaudeMessageContent: Codable {
    case text(String)
    case blocks([ContentBlock])

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .text(let text):
            try container.encode(text)
        case .blocks(let blocks):
            try container.encode(blocks)
        }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let text = try? container.decode(String.self) {
            self = .text(text)
        } else {
            let blocks = try container.decode([ContentBlock].self)
            self = .blocks(blocks)
        }
    }
}

struct ContentBlock: Codable {
    let type: String
    var text: String?
    var id: String?
    var name: String?
    var input: [String: Any]?
    var toolUseId: String?
    var content: String?

    enum CodingKeys: String, CodingKey {
        case type, text, id, name, input
        case toolUseId = "tool_use_id"
        case content
    }

    init(type: String, text: String? = nil, id: String? = nil, name: String? = nil, input: [String: Any]? = nil, toolUseId: String? = nil, content: String? = nil) {
        self.type = type
        self.text = text
        self.id = id
        self.name = name
        self.input = input
        self.toolUseId = toolUseId
        self.content = content
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(type, forKey: .type)
        try container.encodeIfPresent(text, forKey: .text)
        try container.encodeIfPresent(id, forKey: .id)
        try container.encodeIfPresent(name, forKey: .name)
        try container.encodeIfPresent(toolUseId, forKey: .toolUseId)
        try container.encodeIfPresent(content, forKey: .content)
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        type = try container.decode(String.self, forKey: .type)
        text = try container.decodeIfPresent(String.self, forKey: .text)
        id = try container.decodeIfPresent(String.self, forKey: .id)
        name = try container.decodeIfPresent(String.self, forKey: .name)
        toolUseId = try container.decodeIfPresent(String.self, forKey: .toolUseId)
        content = try container.decodeIfPresent(String.self, forKey: .content)
        input = nil
    }

    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = ["type": type]
        if let text { dict["text"] = text }
        if let id { dict["id"] = id }
        if let name { dict["name"] = name }
        if let input { dict["input"] = input }
        if let toolUseId { dict["tool_use_id"] = toolUseId }
        if let content { dict["content"] = content }
        return dict
    }
}

struct StreamEvent {
    let type: StreamEventType
    let index: Int?
    let delta: StreamDelta?
    let contentBlock: ParsedContentBlock?
    let stopReason: String?
}

enum StreamEventType: String {
    case messageStart = "message_start"
    case contentBlockStart = "content_block_start"
    case contentBlockDelta = "content_block_delta"
    case contentBlockStop = "content_block_stop"
    case messageDelta = "message_delta"
    case messageStop = "message_stop"
    case ping
    case error
    case unknown
}

struct StreamDelta {
    let type: String?
    let text: String?
    let partialJson: String?
    let stopReason: String?
}

struct ParsedContentBlock {
    let type: String
    let id: String?
    let name: String?
}

struct ClaudeErrorResponse: Decodable {
    let type: String
    let error: ClaudeError
}

struct ClaudeError: Decodable {
    let type: String
    let message: String
}
