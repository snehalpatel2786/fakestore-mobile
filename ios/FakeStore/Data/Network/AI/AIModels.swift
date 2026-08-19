import Foundation

struct ChatMessage: Identifiable {
    let id: UUID
    let role: MessageRole
    var content: String
    let timestamp: Date
    var toolCalls: [ToolCall]
    var productCards: [Product]
    var isStreaming: Bool

    init(
        id: UUID = UUID(),
        role: MessageRole,
        content: String,
        timestamp: Date = Date(),
        toolCalls: [ToolCall] = [],
        productCards: [Product] = [],
        isStreaming: Bool = false
    ) {
        self.id = id
        self.role = role
        self.content = content
        self.timestamp = timestamp
        self.toolCalls = toolCalls
        self.productCards = productCards
        self.isStreaming = isStreaming
    }
}

enum MessageRole: String, Codable {
    case user
    case assistant
    case system
}

struct ToolCall: Identifiable {
    let id: String
    let name: String
    let input: [String: Any]
    var result: String?
    var status: ToolStatus
    var extractedProducts: [Product]

    init(
        id: String,
        name: String,
        input: [String: Any],
        result: String? = nil,
        status: ToolStatus = .pending,
        extractedProducts: [Product] = []
    ) {
        self.id = id
        self.name = name
        self.input = input
        self.result = result
        self.status = status
        self.extractedProducts = extractedProducts
    }

    var displayName: String {
        switch name {
        case "search_products": return "Searching products"
        case "get_product_details": return "Getting product details"
        case "get_categories": return "Loading categories"
        case "add_to_cart": return "Adding to cart"
        case "view_cart": return "Viewing cart"
        case "get_favorites": return "Checking favorites"
        default: return name
        }
    }

    var icon: String {
        switch name {
        case "search_products": return "magnifyingglass"
        case "get_product_details": return "info.circle"
        case "get_categories": return "tag"
        case "add_to_cart": return "cart.badge.plus"
        case "view_cart": return "cart"
        case "get_favorites": return "heart"
        default: return "gearshape"
        }
    }
}

enum ToolStatus {
    case pending
    case running
    case completed
    case failed
}
