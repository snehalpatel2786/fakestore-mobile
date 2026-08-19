import Foundation

extension Double {
    var currencyFormatted: String {
        self.formatted(.currency(code: "USD"))
    }
}

extension Date {
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
}
