import Foundation

@Observable
class ProductRepository {
    var products: [Product] = []
    var categories: [String] = []
    var isLoading = false
    var errorMessage: String?

    private var hasFetched = false

    func fetchProducts() async {
        guard !hasFetched else { return }
        isLoading = true
        errorMessage = nil

        do {
            let dtos: [ProductDTO] = try await APIClient.shared.fetch(.products)
            products = dtos.map { Product(from: $0) }
            hasFetched = true
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func fetchCategories() async {
        do {
            let cats: [String] = try await APIClient.shared.fetch(.categories)
            categories = cats
        } catch {
            errorMessage = error.localizedDescription
        }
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
        hasFetched = false
        await fetchProducts()
    }
}
