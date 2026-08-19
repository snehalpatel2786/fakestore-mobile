import Foundation
@testable import FakeStore

final class MockProductRepository: ProductRepositoryProtocol {
    var products: [Product] = []
    var categories: [String] = []
    var isLoading = false
    var errorMessage: String?

    var fetchProductsCallCount = 0
    var fetchCategoriesCallCount = 0
    var refreshCallCount = 0

    func fetchProducts() async {
        fetchProductsCallCount += 1
    }

    func fetchCategories() async {
        fetchCategoriesCallCount += 1
    }

    func product(by id: Int) -> Product? {
        products.first { $0.id == id }
    }

    func products(in category: String) -> [Product] {
        products.filter { $0.category == category }
    }

    func search(query: String) -> [Product] {
        guard !query.isEmpty else { return products }
        let lowered = query.lowercased()
        return products.filter {
            $0.title.lowercased().contains(lowered) ||
            $0.description.lowercased().contains(lowered) ||
            $0.category.lowercased().contains(lowered)
        }
    }

    func refreshProducts() async {
        refreshCallCount += 1
    }
}
