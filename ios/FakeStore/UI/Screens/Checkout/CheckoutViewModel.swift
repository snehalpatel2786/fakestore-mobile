import Foundation

@Observable
class CheckoutViewModel {
    var street = ""
    var city = ""
    var zipCode = ""
    var phone = ""
    var payWithCard = true

    var isProcessing = false
    var showSuccessAlert = false
    var errorMessage: String?
    var placedOrder: Order?

    private let cartRepository: any CartRepositoryProtocol
    private let orderRepository: any OrderRepositoryProtocol

    init(cartRepository: any CartRepositoryProtocol, orderRepository: any OrderRepositoryProtocol) {
        self.cartRepository = cartRepository
        self.orderRepository = orderRepository
    }

    var items: [CartItem] {
        cartRepository.items
    }

    var totalAmount: Double {
        cartRepository.totalAmount
    }

    var isFormValid: Bool {
        !street.trimmingCharacters(in: .whitespaces).isEmpty &&
        !city.trimmingCharacters(in: .whitespaces).isEmpty &&
        !zipCode.trimmingCharacters(in: .whitespaces).isEmpty &&
        !phone.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var shippingAddress: String {
        "\(street), \(city), \(zipCode)"
    }

    func placeOrder() async {
        guard isFormValid else {
            errorMessage = "Please fill in all address fields"
            return
        }

        isProcessing = true
        errorMessage = nil

        // Simulate network delay
        try? await Task.sleep(nanoseconds: 1_500_000_000)

        let order = orderRepository.placeOrder(
            items: cartRepository.items,
            totalAmount: cartRepository.totalAmount,
            shippingAddress: shippingAddress
        )

        if let order = order {
            placedOrder = order
            cartRepository.clear()
            showSuccessAlert = true
        } else {
            errorMessage = "Failed to place order. Please try again."
        }

        isProcessing = false
    }
}
