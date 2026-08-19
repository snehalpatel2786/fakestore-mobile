import Foundation

struct CartItem: Identifiable, Codable {
    var id: Int { product.id }
    let product: Product
    var quantity: Int

    var subtotal: Double {
        product.price * Double(quantity)
    }
}
