import Foundation

@Observable
class CartViewModel {
    private let cartRepository: any CartRepositoryProtocol

    init(cartRepository: any CartRepositoryProtocol) {
        self.cartRepository = cartRepository
    }

    var items: [CartItem] {
        cartRepository.items
    }

    var totalAmount: Double {
        cartRepository.totalAmount
    }

    var isEmpty: Bool {
        cartRepository.isEmpty
    }

    var itemCount: Int {
        cartRepository.itemCount
    }

    func updateQuantity(productId: Int, quantity: Int) {
        cartRepository.updateQuantity(productId: productId, quantity: quantity)
    }

    func removeItem(productId: Int) {
        cartRepository.removeItem(productId: productId)
    }

    func removeItems(at offsets: IndexSet) {
        for index in offsets {
            let item = items[index]
            cartRepository.removeItem(productId: item.product.id)
        }
    }
}
