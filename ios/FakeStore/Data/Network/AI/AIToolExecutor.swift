import Foundation

@MainActor
final class AIToolExecutor {
    private let productRepository: any ProductRepositoryProtocol
    private let cartRepository: any CartRepositoryProtocol
    private let favoriteRepository: any FavoriteRepositoryProtocol

    init(
        productRepository: any ProductRepositoryProtocol,
        cartRepository: any CartRepositoryProtocol,
        favoriteRepository: any FavoriteRepositoryProtocol
    ) {
        self.productRepository = productRepository
        self.cartRepository = cartRepository
        self.favoriteRepository = favoriteRepository
    }

    struct ToolResult {
        let json: String
        let products: [Product]
    }

    func execute(name: String, input: [String: Any]) async -> ToolResult {
        switch name {
        case "search_products":
            return searchProducts(input: input)
        case "get_product_details":
            return getProductDetails(input: input)
        case "get_categories":
            return getCategories()
        case "add_to_cart":
            return addToCart(input: input)
        case "view_cart":
            return viewCart()
        case "get_favorites":
            return getFavorites()
        default:
            return ToolResult(json: "{\"error\": \"Unknown tool: \(name)\"}", products: [])
        }
    }

    private func searchProducts(input: [String: Any]) -> ToolResult {
        let query = input["query"] as? String ?? ""
        let category = input["category"] as? String
        let maxPrice = input["max_price"] as? Double
        let minPrice = input["min_price"] as? Double

        var results: [Product]
        if let category {
            results = productRepository.products(in: category)
        } else {
            results = productRepository.search(query: query)
        }

        if !query.isEmpty, category != nil {
            let lowered = query.lowercased()
            results = results.filter {
                $0.title.lowercased().contains(lowered) ||
                $0.description.lowercased().contains(lowered)
            }
        }

        if let minPrice {
            results = results.filter { $0.price >= minPrice }
        }
        if let maxPrice {
            results = results.filter { $0.price <= maxPrice }
        }

        let productDicts = results.prefix(10).map { productToDict($0) }
        let json = dictToJSON(["products": productDicts, "count": productDicts.count])
        return ToolResult(json: json, products: Array(results.prefix(10)))
    }

    private func getProductDetails(input: [String: Any]) -> ToolResult {
        let productId: Int
        if let id = input["product_id"] as? Int {
            productId = id
        } else if let id = input["product_id"] as? Double {
            productId = Int(id)
        } else {
            return ToolResult(json: "{\"error\": \"Invalid product_id\"}", products: [])
        }

        guard let product = productRepository.product(by: productId) else {
            return ToolResult(json: "{\"error\": \"Product not found\"}", products: [])
        }

        let json = dictToJSON(productToDict(product))
        return ToolResult(json: json, products: [product])
    }

    private func getCategories() -> ToolResult {
        let categories = productRepository.categories
        let json = dictToJSON(["categories": categories])
        return ToolResult(json: json, products: [])
    }

    private func addToCart(input: [String: Any]) -> ToolResult {
        let productId: Int
        if let id = input["product_id"] as? Int {
            productId = id
        } else if let id = input["product_id"] as? Double {
            productId = Int(id)
        } else {
            return ToolResult(json: "{\"error\": \"Invalid product_id\"}", products: [])
        }

        let quantity: Int
        if let q = input["quantity"] as? Int {
            quantity = q
        } else if let q = input["quantity"] as? Double {
            quantity = Int(q)
        } else {
            quantity = 1
        }

        guard let product = productRepository.product(by: productId) else {
            return ToolResult(json: "{\"error\": \"Product not found\"}", products: [])
        }

        cartRepository.addItem(product, quantity: quantity)
        let json = dictToJSON([
            "success": true,
            "message": "Added \(quantity)x \(product.title) to cart",
            "cart_total": cartRepository.totalAmount,
            "cart_item_count": cartRepository.itemCount
        ] as [String: Any])
        return ToolResult(json: json, products: [product])
    }

    private func viewCart() -> ToolResult {
        let items = cartRepository.items.map { item -> [String: Any] in
            [
                "product_id": item.product.id,
                "name": item.product.title,
                "price": item.product.price,
                "quantity": item.quantity,
                "subtotal": item.subtotal
            ]
        }
        let json = dictToJSON([
            "items": items,
            "total": cartRepository.totalAmount,
            "item_count": cartRepository.itemCount
        ] as [String: Any])
        let products = cartRepository.items.map(\.product)
        return ToolResult(json: json, products: products)
    }

    private func getFavorites() -> ToolResult {
        let ids = favoriteRepository.favoriteProductIds()
        let products = ids.compactMap { productRepository.product(by: $0) }
        let productDicts = products.map { productToDict($0) }
        let json = dictToJSON(["favorites": productDicts, "count": products.count])
        return ToolResult(json: json, products: products)
    }

    private func productToDict(_ product: Product) -> [String: Any] {
        [
            "id": product.id,
            "title": product.title,
            "price": product.price,
            "category": product.category,
            "rating": product.ratingValue,
            "rating_count": product.ratingCount,
            "image_url": product.imageUrl,
            "description": String(product.description.prefix(150))
        ]
    }

    private func dictToJSON(_ dict: Any) -> String {
        guard let data = try? JSONSerialization.data(withJSONObject: dict, options: .sortedKeys),
              let string = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return string
    }
}
