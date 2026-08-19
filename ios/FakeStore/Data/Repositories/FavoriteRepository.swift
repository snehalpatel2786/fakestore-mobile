import Foundation
import SwiftData

@Observable
class FavoriteRepository {
    private var modelContext: ModelContext
    var favoriteIds: Set<Int> = []

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        loadFavorites()
    }

    func loadFavorites() {
        let descriptor = FetchDescriptor<FavoriteItem>()
        if let items = try? modelContext.fetch(descriptor) {
            favoriteIds = Set(items.map { $0.productId })
        }
    }

    func toggleFavorite(productId: Int) {
        if isFavorite(productId: productId) {
            removeFavorite(productId: productId)
        } else {
            addFavorite(productId: productId)
        }
    }

    func addFavorite(productId: Int) {
        let item = FavoriteItem(productId: productId)
        modelContext.insert(item)
        try? modelContext.save()
        favoriteIds.insert(productId)
    }

    func removeFavorite(productId: Int) {
        let descriptor = FetchDescriptor<FavoriteItem>(
            predicate: #Predicate { $0.productId == productId }
        )
        if let items = try? modelContext.fetch(descriptor) {
            for item in items {
                modelContext.delete(item)
            }
            try? modelContext.save()
        }
        favoriteIds.remove(productId)
    }

    func isFavorite(productId: Int) -> Bool {
        favoriteIds.contains(productId)
    }

    func favoriteProductIds() -> [Int] {
        Array(favoriteIds)
    }
}
