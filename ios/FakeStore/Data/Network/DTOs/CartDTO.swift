import Foundation

struct CartDTO: Codable {
    let id: Int
    let userId: Int
    let date: String
    let products: [CartProductDTO]
}

struct CartProductDTO: Codable {
    let productId: Int
    let quantity: Int
}
