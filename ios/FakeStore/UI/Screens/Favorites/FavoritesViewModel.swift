import Foundation

@Observable
class FavoritesViewModel {
    private let productRepository: ProductRepository
    private let favoriteRepository: FavoriteRepository

    init(productRepository: ProductRepository, favoriteRepository: FavoriteRepository) {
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
