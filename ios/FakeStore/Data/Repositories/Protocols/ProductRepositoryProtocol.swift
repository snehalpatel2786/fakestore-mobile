import Foundation

protocol ProductRepositoryProtocol: AnyObject {
    var products: [Product] { get }
    var categories: [String] { get }
    var isLoading: Bool { get }
    var errorMessage: String? { get }

    func fetchProducts() async
    func fetchCategories() async
    func product(by id: Int) -> Product?
    func products(in category: String) -> [Product]
    func search(query: String) -> [Product]
    func refreshProducts() async
}

extension ProductRepository: ProductRepositoryProtocol {}
