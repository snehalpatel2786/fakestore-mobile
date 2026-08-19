import Foundation

@Observable
class CartRepository {
    var items: [CartItem] = []

    var totalAmount: Double {
        items.reduce(0) { $0 + ($1.product.price * Double($1.quantity)) }
    }

    var itemCount: Int {
        items.reduce(0) { $0 + $1.quantity }
    }

    var isEmpty: Bool {
        items.isEmpty
    }

    func addItem(_ product: Product, quantity: Int = 1) {
        if let index = items.firstIndex(where: { $0.product.id == product.id }) {
            items[index].quantity += quantity
        } else {
            items.append(CartItem(product: product, quantity: quantity))
        }
    }

    func removeItem(productId: Int) {
        items.removeAll { $0.product.id == productId }
    }

    func updateQuantity(productId: Int, quantity: Int) {
        if let index = items.firstIndex(where: { $0.product.id == productId }) {
            if quantity <= 0 {
                items.remove(at: index)
            } else {
                items[index].quantity = quantity
            }
        }
    }

    func quantityForProduct(_ productId: Int) -> Int {
        items.first { $0.product.id == productId }?.quantity ?? 0
    }

    func isInCart(_ productId: Int) -> Bool {
        items.contains { $0.product.id == productId }
    }

    func clear() {
        items.removeAll()
    }
}
