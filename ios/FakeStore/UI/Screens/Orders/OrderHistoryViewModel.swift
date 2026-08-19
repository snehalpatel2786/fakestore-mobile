import Foundation

@Observable
class OrderHistoryViewModel {
    private let orderRepository: OrderRepository

    init(orderRepository: OrderRepository) {
        self.orderRepository = orderRepository
    }

    var orders: [Order] {
        orderRepository.orders
    }

    var isEmpty: Bool {
        orders.isEmpty
    }

    func refresh() {
        orderRepository.loadOrders()
    }
}
