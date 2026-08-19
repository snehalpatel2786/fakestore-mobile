import Foundation

@Observable
class ProductDetailViewModel {
    let product: Product
    private let cartRepository: any CartRepositoryProtocol
    private let favoriteRepository: any FavoriteRepositoryProtocol

    var showAddedToCartAlert = false

    init(product: Product, cartRepository: any CartRepositoryProtocol, favoriteRepository: any FavoriteRepositoryProtocol) {
        self.product = product
        self.cartRepository = cartRepository
        self.favoriteRepository = favoriteRepository
    }

    var isFavorite: Bool {
        favoriteRepository.isFavorite(productId: product.id)
    }

    var isInCart: Bool {
        cartRepository.isInCart(product.id)
    }

    var currentQuantity: Int {
        cartRepository.quantityForProduct(product.id)
    }

    func toggleFavorite() {
        favoriteRepository.toggleFavorite(productId: product.id)
    }

    func addToCart() {
        cartRepository.addItem(product)
        showAddedToCartAlert = true
    }

    func updateQuantity(_ newQuantity: Int) {
        cartRepository.updateQuantity(productId: product.id, quantity: newQuantity)
    }

    func removeFromCart() {
        cartRepository.removeItem(productId: product.id)
    }
}
