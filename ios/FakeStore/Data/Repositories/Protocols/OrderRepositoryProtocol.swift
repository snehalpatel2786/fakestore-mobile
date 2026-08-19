import Foundation

protocol OrderRepositoryProtocol: AnyObject {
    var orders: [Order] { get }

    func loadOrders()
    func placeOrder(items: [CartItem], totalAmount: Double, shippingAddress: String) -> Order?
}

extension OrderRepository: OrderRepositoryProtocol {}
