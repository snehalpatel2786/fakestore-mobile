import Foundation

protocol CartRepositoryProtocol: AnyObject {
    var items: [CartItem] { get }
    var totalAmount: Double { get }
    var itemCount: Int { get }
    var isEmpty: Bool { get }

    func addItem(_ product: Product, quantity: Int)
    func removeItem(productId: Int)
    func updateQuantity(productId: Int, quantity: Int)
    func quantityForProduct(_ productId: Int) -> Int
    func isInCart(_ productId: Int) -> Bool
    func clear()
}

extension CartRepositoryProtocol {
    func addItem(_ product: Product) {
        addItem(product, quantity: 1)
    }
}

extension CartRepository: CartRepositoryProtocol {}
