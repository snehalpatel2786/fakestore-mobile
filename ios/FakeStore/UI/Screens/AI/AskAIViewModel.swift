import Foundation

@Observable
class AskAIViewModel {
    private let aiRepository: any AIRepositoryProtocol

    var inputText = ""

    init(aiRepository: any AIRepositoryProtocol) {
        self.aiRepository = aiRepository
    }

    var messages: [ChatMessage] {
        aiRepository.messages
    }

    var isProcessing: Bool {
        aiRepository.isProcessing
    }

    var errorMessage: String? {
        aiRepository.errorMessage
    }

    var hasApiKey: Bool {
        aiRepository.hasApiKey()
    }

    var canSend: Bool {
        !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isProcessing
    }

    func sendMessage() async {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        inputText = ""
        await aiRepository.sendMessage(text)
    }

    func clearChat() {
        aiRepository.clearConversation()
    }

    func setApiKey(_ key: String) {
        aiRepository.updateApiKey(key)
    }
}
