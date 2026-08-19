import Foundation

struct Product: Identifiable, Hashable, Codable {
    let id: Int
    let title: String
    let price: Double
    let description: String
    let category: String
    let imageUrl: String
    let ratingValue: Double
    let ratingCount: Int

    init(id: Int, title: String, price: Double, description: String, category: String, imageUrl: String, ratingValue: Double, ratingCount: Int) {
        self.id = id
        self.title = title
        self.price = price
        self.description = description
        self.category = category
        self.imageUrl = imageUrl
        self.ratingValue = ratingValue
        self.ratingCount = ratingCount
    }

    init(from dto: ProductDTO) {
        self.id = dto.id
        self.title = dto.title
        self.price = dto.price
        self.description = dto.description
        self.category = dto.category
        self.imageUrl = dto.image
        self.ratingValue = dto.rating.rate
        self.ratingCount = dto.rating.count
    }
}
