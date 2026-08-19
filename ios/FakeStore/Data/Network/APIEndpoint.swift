import Foundation

enum APIEndpoint {
    case products
    case product(id: Int)
    case categories
    case productsByCategory(String)
    case login(username: String, password: String)
    case user(id: Int)
    case register(UserDTO)

    var path: String {
        switch self {
        case .products:
            return "/products"
        case .product(let id):
            return "/products/\(id)"
        case .categories:
            return "/products/categories"
        case .productsByCategory(let category):
            return "/products/category/\(category)"
        case .login:
            return "/auth/login"
        case .user(let id):
            return "/users/\(id)"
        case .register:
            return "/users"
        }
    }

    var method: String {
        switch self {
        case .products, .product, .categories, .productsByCategory, .user:
            return "GET"
        case .login, .register:
            return "POST"
        }
    }

    var body: Data? {
        switch self {
        case .login(let username, let password):
            let request = LoginRequest(username: username, password: password)
            return try? JSONEncoder().encode(request)
        case .register(let user):
            return try? JSONEncoder().encode(user)
        default:
            return nil
        }
    }

    func url(baseURL: String) -> URL? {
        URL(string: baseURL + path)
    }
}
