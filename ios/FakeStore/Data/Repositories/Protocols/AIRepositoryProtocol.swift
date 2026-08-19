import Foundation

protocol AIRepositoryProtocol: AnyObject {
    var messages: [ChatMessage] { get }
    var isProcessing: Bool { get }
    var errorMessage: String? { get }

    func sendMessage(_ content: String) async
    func clearConversation()
    func updateApiKey(_ key: String)
    func hasApiKey() -> Bool
}
