import Foundation

@Observable
class SearchViewModel {
    var searchText = ""
    var selectedCategory: String? = nil

    private let productRepository: any ProductRepositoryProtocol

    init(productRepository: any ProductRepositoryProtocol) {
        self.productRepository = productRepository
    }

    var categories: [String] {
        productRepository.categories
    }

    var filteredProducts: [Product] {
        var results = productRepository.search(query: searchText)
        if let category = selectedCategory {
            results = results.filter { $0.category == category }
        }
        return results
    }

    var hasResults: Bool {
        !filteredProducts.isEmpty
    }

    func selectCategory(_ category: String?) {
        if selectedCategory == category {
            selectedCategory = nil
        } else {
            selectedCategory = category
        }
    }

    func clearSearch() {
        searchText = ""
        selectedCategory = nil
    }
}
