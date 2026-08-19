import SwiftUI

struct CartView: View {
    @Environment(CartRepository.self) private var cartRepository
    @State private var viewModel: CartViewModel?
    @State private var navigateToCheckout = false
    var orderRepository: OrderRepository

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    if vm.isEmpty {
                        emptyState
                    } else {
                        cartContent(vm)
                    }
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Cart")
            .onAppear {
                if viewModel == nil {
                    viewModel = CartViewModel(cartRepository: cartRepository)
                }
            }
            .navigationDestination(isPresented: $navigateToCheckout) {
                CheckoutView(
                    cartRepository: cartRepository,
                    orderRepository: orderRepository
                )
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Image(systemName: "cart")
                .font(.system(size: 60))
                .foregroundStyle(AppTheme.Colors.secondaryLabel)

            Text("Your cart is empty")
                .font(AppTheme.Fonts.title)
                .foregroundStyle(AppTheme.Colors.label)

            Text("Browse products and add items to your cart")
                .font(AppTheme.Fonts.body)
                .foregroundStyle(AppTheme.Colors.secondaryLabel)
                .multilineTextAlignment(.center)
        }
        .padding(AppTheme.Spacing.xxxl)
        .accessibilityIdentifier("cart_empty_state")
    }

    private func cartContent(_ vm: CartViewModel) -> some View {
        VStack(spacing: 0) {
            List {
                ForEach(vm.items) { item in
                    CartItemRowView(
                        item: item,
                        onQuantityChange: { newQty in
                            vm.updateQuantity(productId: item.product.id, quantity: newQty)
                        },
                        onDelete: {
                            vm.removeItem(productId: item.product.id)
                        }
                    )
                }
                .onDelete { offsets in
                    vm.removeItems(at: offsets)
                }
            }
            .listStyle(.plain)
            .accessibilityIdentifier("cart_item_list")

            // Bottom bar
            VStack(spacing: AppTheme.Spacing.md) {
                Divider()

                HStack {
                    VStack(alignment: .leading) {
                        Text("Subtotal")
                            .font(AppTheme.Fonts.subheadline)
                            .foregroundStyle(AppTheme.Colors.secondaryLabel)
                        Text(vm.totalAmount.currencyFormatted)
                            .font(AppTheme.Fonts.largeTitle)
                            .foregroundStyle(AppTheme.Colors.label)
                    }
                    .accessibilityIdentifier("cart_subtotal_text")

                    Spacer()

                    Button {
                        navigateToCheckout = true
                    } label: {
                        Text("Checkout (\(vm.itemCount))")
                            .font(AppTheme.Fonts.headline)
                            .padding(.horizontal, AppTheme.Spacing.xl)
                            .padding(.vertical, AppTheme.Spacing.md)
                            .background(AppTheme.Colors.primary)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium))
                    }
                    .accessibilityIdentifier("cart_checkout_button")
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                .padding(.bottom, AppTheme.Spacing.md)
            }
            .background(AppTheme.Colors.background)
        }
    }
}
