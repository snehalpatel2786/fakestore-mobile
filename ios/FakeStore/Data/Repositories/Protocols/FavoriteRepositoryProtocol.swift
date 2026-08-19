import Foundation

protocol FavoriteRepositoryProtocol: AnyObject {
    var favoriteIds: Set<Int> { get }

    func loadFavorites()
    func toggleFavorite(productId: Int)
    func addFavorite(productId: Int)
    func removeFavorite(productId: Int)
    func isFavorite(productId: Int) -> Bool
    func favoriteProductIds() -> [Int]
}

extension FavoriteRepository: FavoriteRepositoryProtocol {}
