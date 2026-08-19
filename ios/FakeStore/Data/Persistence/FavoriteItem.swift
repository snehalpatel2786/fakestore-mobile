import Foundation
import SwiftData

@Model
final class FavoriteItem {
    @Attribute(.unique) var productId: Int
    var dateAdded: Date

    init(productId: Int, dateAdded: Date = Date()) {
        self.productId = productId
        self.dateAdded = dateAdded
    }
}
