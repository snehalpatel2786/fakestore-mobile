import Foundation
@testable import FakeStore

final class MockOrderRepository: OrderRepositoryProtocol {
    var orders: [Order] = []

    var loadOrdersCallCount = 0
    var placeOrderCallCount = 0
    var stubbedPlaceOrderResult: Order?
    var shouldFailPlaceOrder = false

    func loadOrders() {
        loadOrdersCallCount += 1
    }

    func placeOrder(items: [CartItem], totalAmount: Double, shippingAddress: String) -> Order? {
        placeOrderCallCount += 1
        if shouldFailPlaceOrder {
            return nil
        }
        let order = stubbedPlaceOrderResult ?? Order(
            items: items,
            totalAmount: totalAmount,
            shippingAddress: shippingAddress
        )
        orders.insert(order, at: 0)
        return order
    }
}
