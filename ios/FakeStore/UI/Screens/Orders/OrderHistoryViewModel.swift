import Foundation

@Observable
class OrderHistoryViewModel {
    private let orderRepository: any OrderRepositoryProtocol

    init(orderRepository: any OrderRepositoryProtocol) {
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
