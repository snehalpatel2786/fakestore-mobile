import Foundation
@testable import FakeStore

final class MockFavoriteRepository: FavoriteRepositoryProtocol {
    var favoriteIds: Set<Int> = []

    var toggleCallCount = 0
    var addCallCount = 0
    var removeCallCount = 0

    func loadFavorites() {}

    func toggleFavorite(productId: Int) {
        toggleCallCount += 1
        if favoriteIds.contains(productId) {
            favoriteIds.remove(productId)
        } else {
            favoriteIds.insert(productId)
        }
    }

    func addFavorite(productId: Int) {
        addCallCount += 1
        favoriteIds.insert(productId)
    }

    func removeFavorite(productId: Int) {
        removeCallCount += 1
        favoriteIds.remove(productId)
    }

    func isFavorite(productId: Int) -> Bool {
        favoriteIds.contains(productId)
    }

    func favoriteProductIds() -> [Int] {
        Array(favoriteIds)
    }
}
