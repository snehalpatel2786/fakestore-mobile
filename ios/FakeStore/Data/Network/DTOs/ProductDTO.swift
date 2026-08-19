import Foundation

struct ProductDTO: Codable, Identifiable {
    let id: Int
    let title: String
    let price: Double
    let description: String
    let category: String
    let image: String
    let rating: RatingDTO
}

struct RatingDTO: Codable {
    let rate: Double
    let count: Int
}
