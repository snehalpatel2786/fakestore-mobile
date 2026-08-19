import Foundation
import SwiftData

@Observable
class OrderRepository {
    private var modelContext: ModelContext
    var orders: [Order] = []

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        loadOrders()
    }

    func loadOrders() {
        let descriptor = FetchDescriptor<OrderRecord>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        if let records = try? modelContext.fetch(descriptor) {
            orders = records.compactMap { Order(from: $0) }
        }
    }

    func placeOrder(items: [CartItem], totalAmount: Double, shippingAddress: String) -> Order? {
        let encoder = JSONEncoder()
        guard let itemsData = try? encoder.encode(items) else { return nil }

        let record = OrderRecord(
            itemsData: itemsData,
            totalAmount: totalAmount,
            shippingAddress: shippingAddress
        )
        modelContext.insert(record)
        try? modelContext.save()

        let order = Order(from: record)
        if let order = order {
            orders.insert(order, at: 0)
        }
        return order
    }
}
