import SwiftUI

struct CheckoutView: View {
    @State private var viewModel: CheckoutViewModel
    @Environment(\.dismiss) private var dismiss

    init(cartRepository: CartRepository, orderRepository: OrderRepository) {
        self._viewModel = State(initialValue: CheckoutViewModel(
            cartRepository: cartRepository,
            orderRepository: orderRepository
        ))
    }

    var body: some View {
        Form {
            // Order Summary
            Section("Order Summary") {
                ForEach(viewModel.items) { item in
                    HStack {
                        Text(item.product.title)
                            .font(AppTheme.Fonts.subheadline)
                            .lineLimit(1)
                        Spacer()
                        Text("x\(item.quantity)")
                            .font(AppTheme.Fonts.caption)
                            .foregroundStyle(AppTheme.Colors.secondaryLabel)
                        Text(item.subtotal.currencyFormatted)
                            .font(AppTheme.Fonts.headline)
                    }
                    .accessibilityIdentifier("checkout_item_\(item.id)")
                }

                HStack {
                    Text("Total")
                        .font(AppTheme.Fonts.headline)
                    Spacer()
                    Text(viewModel.totalAmount.currencyFormatted)
                        .font(AppTheme.Fonts.price)
                        .foregroundStyle(AppTheme.Colors.primary)
                }
                .accessibilityIdentifier("checkout_total")
            }

            // Shipping Address
            Section("Shipping Address") {
                TextField("Street Address", text: $viewModel.street)
                    .textContentType(.streetAddressLine1)
                    .accessibilityIdentifier("checkout_address_street")

                TextField("City", text: $viewModel.city)
                    .textContentType(.addressCity)
                    .accessibilityIdentifier("checkout_address_city")

                TextField("ZIP Code", text: $viewModel.zipCode)
                    .textContentType(.postalCode)
                    .keyboardType(.numberPad)
                    .accessibilityIdentifier("checkout_address_zip")

                TextField("Phone Number", text: $viewModel.phone)
                    .textContentType(.telephoneNumber)
                    .keyboardType(.phonePad)
                    .accessibilityIdentifier("checkout_phone")
            }

            // Payment Method
            Section("Payment Method") {
                Toggle(isOn: $viewModel.payWithCard) {
                    HStack {
                        Image(systemName: viewModel.payWithCard ? "creditcard.fill" : "banknote.fill")
                        Text(viewModel.payWithCard ? "Credit Card" : "Cash on Delivery")
                    }
                }
                .accessibilityIdentifier("checkout_payment_toggle")
            }

            // Error message
            if let error = viewModel.errorMessage {
                Section {
                    Text(error)
                        .foregroundStyle(AppTheme.Colors.destructive)
                        .font(AppTheme.Fonts.subheadline)
                        .accessibilityIdentifier("checkout_error_message")
                }
            }

            // Place Order
            Section {
                Button {
                    Task {
                        await viewModel.placeOrder()
                    }
                } label: {
                    HStack {
                        Spacer()
                        if viewModel.isProcessing {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Place Order")
                                .font(AppTheme.Fonts.headline)
                        }
                        Spacer()
                    }
                    .padding(AppTheme.Spacing.md)
                    .background(viewModel.isFormValid ? AppTheme.Colors.primary : AppTheme.Colors.secondaryLabel)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium))
                }
                .disabled(!viewModel.isFormValid || viewModel.isProcessing)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                .accessibilityIdentifier("checkout_place_order_button")
            }
        }
        .navigationTitle("Checkout")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Order Placed!", isPresented: $viewModel.showSuccessAlert) {
            Button("OK") {
                dismiss()
            }
            .accessibilityIdentifier("checkout_success_ok_button")
        } message: {
            Text("Your order has been placed successfully. You can track it in your order history.")
        }
    }
}
