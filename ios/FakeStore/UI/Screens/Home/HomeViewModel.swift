import Foundation

@Observable
class HomeViewModel {
    var selectedCategory: String? = nil
    var isLoading = false

    private let productRepository: any ProductRepositoryProtocol

    init(productRepository: any ProductRepositoryProtocol) {
        self.productRepository = productRepository
    }

    var products: [Product] {
        if let category = selectedCategory {
            return productRepository.products(in: category)
        }
        return productRepository.products
    }

    var categories: [String] {
        productRepository.categories
    }

    var errorMessage: String? {
        productRepository.errorMessage
    }

    func loadData() async {
        isLoading = true
        async let fetchProducts: () = productRepository.fetchProducts()
        async let fetchCategories: () = productRepository.fetchCategories()
        _ = await (fetchProducts, fetchCategories)
        isLoading = false
    }

    func refresh() async {
        await productRepository.refreshProducts()
        await productRepository.fetchCategories()
    }

    func selectCategory(_ category: String?) {
        if selectedCategory == category {
            selectedCategory = nil
        } else {
            selectedCategory = category
        }
    }
}
