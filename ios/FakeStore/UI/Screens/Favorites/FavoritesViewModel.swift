import Foundation

@Observable
class FavoritesViewModel {
    private let productRepository: any ProductRepositoryProtocol
    private let favoriteRepository: any FavoriteRepositoryProtocol

    init(productRepository: any ProductRepositoryProtocol, favoriteRepository: any FavoriteRepositoryProtocol) {
        self.productRepository = productRepository
        self.favoriteRepository = favoriteRepository
    }

    var favoriteProducts: [Product] {
        let ids = favoriteRepository.favoriteProductIds()
        return ids.compactMap { productRepository.product(by: $0) }
    }

    var isEmpty: Bool {
        favoriteProducts.isEmpty
    }

    func isFavorite(productId: Int) -> Bool {
        favoriteRepository.isFavorite(productId: productId)
    }

    func toggleFavorite(productId: Int) {
        favoriteRepository.toggleFavorite(productId: productId)
    }
}
