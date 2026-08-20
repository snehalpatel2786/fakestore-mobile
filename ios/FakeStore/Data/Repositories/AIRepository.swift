import Foundation

@Observable
@MainActor
class AIRepository: AIRepositoryProtocol {
    private(set) var messages: [ChatMessage] = []
    private(set) var isProcessing = false
    private(set) var errorMessage: String?

    private let apiService: ClaudeAPIService
    private let toolExecutor: AIToolExecutor
    private static let apiKeyKeychainKey = "claude_api_key"

    init(
        productRepository: any ProductRepositoryProtocol,
        cartRepository: any CartRepositoryProtocol,
        favoriteRepository: any FavoriteRepositoryProtocol
    ) {
        let storedKey = KeychainHelper.read(key: Self.apiKeyKeychainKey).flatMap { String(data: $0, encoding: .utf8) } ?? ""
        self.apiService = ClaudeAPIService(apiKey: storedKey)
        self.toolExecutor = AIToolExecutor(
            productRepository: productRepository,
            cartRepository: cartRepository,
            favoriteRepository: favoriteRepository
        )
    }

    func sendMessage(_ content: String) async {
        guard hasApiKey() else {
            errorMessage = AIServiceError.noApiKey.errorDescription
            return
        }

        let userMessage = ChatMessage(role: .user, content: content)
        messages.append(userMessage)
        isProcessing = true
        errorMessage = nil

        do {
            try await processConversation()
        } catch {
            errorMessage = error.localizedDescription
            if let lastIndex = messages.indices.last, messages[lastIndex].role == .assistant, messages[lastIndex].isStreaming {
                messages[lastIndex].isStreaming = false
                if messages[lastIndex].content.isEmpty {
                    messages.removeLast()
                }
            }
        }

        isProcessing = false
    }

    func clearConversation() {
        messages.removeAll()
        errorMessage = nil
    }

    func updateApiKey(_ key: String) {
        if let data = key.data(using: .utf8) {
            KeychainHelper.save(key: Self.apiKeyKeychainKey, data: data)
        }
        Task { await apiService.updateApiKey(key) }
    }

    func hasApiKey() -> Bool {
        guard let data = KeychainHelper.read(key: Self.apiKeyKeychainKey),
              let key = String(data: data, encoding: .utf8) else { return false }
        return !key.isEmpty
    }

    private func processConversation() async throws {
        var continueLoop = true

        while continueLoop {
            let claudeMessages = buildClaudeMessages()

            var assistantMessage = ChatMessage(role: .assistant, content: "", isStreaming: true)
            messages.append(assistantMessage)
            let assistantIndex = messages.count - 1

            var currentToolUseId: String?
            var currentToolName: String?
            var toolInputJson = ""
            var pendingToolCalls: [(id: String, name: String, input: [String: Any])] = []
            var stopReason: String?

            let stream = await apiService.streamMessage(messages: claudeMessages)

            for try await event in stream {
                switch event.type {
                case .contentBlockStart:
                    if let block = event.contentBlock {
                        if block.type == "tool_use" {
                            currentToolUseId = block.id
                            currentToolName = block.name
                            toolInputJson = ""

                            var toolCall = ToolCall(
                                id: block.id ?? UUID().uuidString,
                                name: block.name ?? "unknown",
                                input: [:],
                                status: .running
                            )
                            messages[assistantIndex].toolCalls.append(toolCall)
                        }
                    }

                case .contentBlockDelta:
                    if let delta = event.delta {
                        if let text = delta.text {
                            messages[assistantIndex].content += text
                        }
                        if let partialJson = delta.partialJson {
                            toolInputJson += partialJson
                        }
                    }

                case .contentBlockStop:
                    if let toolId = currentToolUseId, let toolName = currentToolName {
                        let input = (try? JSONSerialization.jsonObject(
                            with: Data(toolInputJson.utf8)
                        ) as? [String: Any]) ?? [:]

                        pendingToolCalls.append((id: toolId, name: toolName, input: input))

                        if let idx = messages[assistantIndex].toolCalls.firstIndex(where: { $0.id == toolId }) {
                            messages[assistantIndex].toolCalls[idx].status = .completed
                        }

                        currentToolUseId = nil
                        currentToolName = nil
                        toolInputJson = ""
                    }

                case .messageDelta:
                    stopReason = event.stopReason ?? event.delta?.stopReason

                default:
                    break
                }
            }

            messages[assistantIndex].isStreaming = false

            if stopReason == "tool_use", !pendingToolCalls.isEmpty {
                for call in pendingToolCalls {
                    let result = await toolExecutor.execute(name: call.name, input: call.input)

                    if let idx = messages[assistantIndex].toolCalls.firstIndex(where: { $0.id == call.id }) {
                        messages[assistantIndex].toolCalls[idx].result = result.json
                        messages[assistantIndex].toolCalls[idx].status = .completed
                        messages[assistantIndex].toolCalls[idx].extractedProducts = result.products
                    }

                    messages[assistantIndex].productCards.append(contentsOf: result.products)
                }
                // Tool results will be included in next iteration via buildClaudeMessages
                continueLoop = true
            } else {
                continueLoop = false
            }
        }
    }

    private func buildClaudeMessages() -> [ClaudeMessage] {
        var claudeMessages: [ClaudeMessage] = []

        for message in messages {
            switch message.role {
            case .user:
                claudeMessages.append(ClaudeMessage(
                    role: "user",
                    content: .text(message.content)
                ))

            case .assistant:
                var blocks: [ContentBlock] = []
                if !message.content.isEmpty {
                    blocks.append(ContentBlock(type: "text", text: message.content))
                }
                for toolCall in message.toolCalls {
                    blocks.append(ContentBlock(
                        type: "tool_use",
                        id: toolCall.id,
                        name: toolCall.name,
                        input: toolCall.input
                    ))
                }
                if !blocks.isEmpty {
                    claudeMessages.append(ClaudeMessage(
                        role: "assistant",
                        content: .blocks(blocks)
                    ))
                }

                let toolResults = message.toolCalls.filter { $0.result != nil }
                if !toolResults.isEmpty {
                    let resultBlocks = toolResults.map { call in
                        ContentBlock(
                            type: "tool_result",
                            toolUseId: call.id,
                            content: call.result
                        )
                    }
                    claudeMessages.append(ClaudeMessage(
                        role: "user",
                        content: .blocks(resultBlocks)
                    ))
                }

            case .system:
                break
            }
        }

        return claudeMessages
    }
}
