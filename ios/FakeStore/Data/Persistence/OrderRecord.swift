import Foundation
import SwiftData

@Model
final class OrderRecord {
    var id: String
    var itemsData: Data
    var totalAmount: Double
    var date: Date
    var status: String
    var shippingAddress: String

    init(id: String = UUID().uuidString, itemsData: Data, totalAmount: Double, date: Date = Date(), status: String = "placed", shippingAddress: String) {
        self.id = id
        self.itemsData = itemsData
        self.totalAmount = totalAmount
        self.date = date
        self.status = status
        self.shippingAddress = shippingAddress
    }
}
