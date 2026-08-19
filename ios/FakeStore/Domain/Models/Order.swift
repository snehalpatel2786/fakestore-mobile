import Foundation

enum OrderStatus: String, Codable, CaseIterable {
    case placed = "placed"
    case shipped = "shipped"
    case delivered = "delivered"

    var displayName: String {
        switch self {
        case .placed: return "Placed"
        case .shipped: return "Shipped"
        case .delivered: return "Delivered"
        }
    }

    var icon: String {
        switch self {
        case .placed: return "clock.fill"
        case .shipped: return "shippingbox.fill"
        case .delivered: return "checkmark.circle.fill"
        }
    }
}

struct Order: Identifiable, Codable {
    let id: String
    let items: [CartItem]
    let totalAmount: Double
    let date: Date
    let status: OrderStatus
    let shippingAddress: String

    var itemCount: Int {
        items.reduce(0) { $0 + $1.quantity }
    }

    init(id: String = UUID().uuidString, items: [CartItem], totalAmount: Double, date: Date = Date(), status: OrderStatus = .placed, shippingAddress: String) {
        self.id = id
        self.items = items
        self.totalAmount = totalAmount
        self.date = date
        self.status = status
        self.shippingAddress = shippingAddress
    }

    init?(from record: OrderRecord) {
        let decoder = JSONDecoder()
        guard let items = try? decoder.decode([CartItem].self, from: record.itemsData) else {
            return nil
        }
        self.id = record.id
        self.items = items
        self.totalAmount = record.totalAmount
        self.date = record.date
        self.status = OrderStatus(rawValue: record.status) ?? .placed
        self.shippingAddress = record.shippingAddress
    }
}
