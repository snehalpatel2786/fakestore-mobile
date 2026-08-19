import SwiftUI

struct OrderHistoryView: View {
    @State private var viewModel: OrderHistoryViewModel

    init(orderRepository: OrderRepository) {
        self._viewModel = State(initialValue: OrderHistoryViewModel(orderRepository: orderRepository))
    }

    var body: some View {
        Group {
            if viewModel.isEmpty {
                VStack(spacing: AppTheme.Spacing.lg) {
                    Image(systemName: "bag")
                        .font(.system(size: 60))
                        .foregroundStyle(AppTheme.Colors.secondaryLabel)

                    Text("No Orders Yet")
                        .font(AppTheme.Fonts.title)
                        .foregroundStyle(AppTheme.Colors.label)

                    Text("Your order history will appear here after you make a purchase")
                        .font(AppTheme.Fonts.body)
                        .foregroundStyle(AppTheme.Colors.secondaryLabel)
                        .multilineTextAlignment(.center)
                }
                .padding(AppTheme.Spacing.xxxl)
                .accessibilityIdentifier("orders_empty_state")
            } else {
                List {
                    ForEach(viewModel.orders) { order in
                        DisclosureGroup {
                            orderDetailContent(order)
                        } label: {
                            orderRowLabel(order)
                        }
                        .accessibilityIdentifier("order_item_\(order.id)")
                    }
                }
                .listStyle(.insetGrouped)
                .accessibilityIdentifier("orders_list")
            }
        }
        .navigationTitle("Order History")
        .onAppear {
            viewModel.refresh()
        }
    }

    private func orderRowLabel(_ order: Order) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text("Order #\(order.id.prefix(8))")
                    .font(AppTheme.Fonts.headline)

                Text(order.date.formattedDate)
                    .font(AppTheme.Fonts.caption)
                    .foregroundStyle(AppTheme.Colors.secondaryLabel)

                Text("\(order.itemCount) item\(order.itemCount == 1 ? "" : "s") - \(order.totalAmount.currencyFormatted)")
                    .font(AppTheme.Fonts.subheadline)
                    .foregroundStyle(AppTheme.Colors.secondaryLabel)
            }

            Spacer()

            statusBadge(order.status)
                .accessibilityIdentifier("order_status_badge")
        }
    }

    private func orderDetailContent(_ order: Order) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            ForEach(order.items) { item in
                HStack {
                    AsyncImage(url: URL(string: item.product.imageUrl)) { phase in
                        if case .success(let image) = phase {
                            image.resizable().aspectRatio(contentMode: .fit)
                        } else {
                            Image(systemName: "photo")
                                .foregroundStyle(AppTheme.Colors.secondaryLabel)
                        }
                    }
                    .frame(width: 40, height: 40)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 4))

                    VStack(alignment: .leading) {
                        Text(item.product.title)
                            .font(AppTheme.Fonts.caption)
                            .lineLimit(1)
                        Text("Qty: \(item.quantity)")
                            .font(AppTheme.Fonts.caption)
                            .foregroundStyle(AppTheme.Colors.secondaryLabel)
                    }

                    Spacer()

                    Text(item.subtotal.currencyFormatted)
                        .font(AppTheme.Fonts.subheadline)
                }
            }

            Divider()

            HStack {
                Image(systemName: "mappin.circle")
                Text(order.shippingAddress)
                    .font(AppTheme.Fonts.caption)
                    .foregroundStyle(AppTheme.Colors.secondaryLabel)
            }

            HStack {
                Text("Total:")
                    .font(AppTheme.Fonts.headline)
                Spacer()
                Text(order.totalAmount.currencyFormatted)
                    .font(AppTheme.Fonts.price)
                    .foregroundStyle(AppTheme.Colors.primary)
            }
        }
    }

    private func statusBadge(_ status: OrderStatus) -> some View {
        HStack(spacing: AppTheme.Spacing.xs) {
            Image(systemName: status.icon)
                .font(.caption2)
            Text(status.displayName)
                .font(AppTheme.Fonts.caption)
        }
        .padding(.horizontal, AppTheme.Spacing.sm)
        .padding(.vertical, AppTheme.Spacing.xs)
        .background(statusColor(status).opacity(0.15))
        .foregroundStyle(statusColor(status))
        .clipShape(Capsule())
    }

    private func statusColor(_ status: OrderStatus) -> Color {
        switch status {
        case .placed: return AppTheme.Colors.warning
        case .shipped: return AppTheme.Colors.primary
        case .delivered: return AppTheme.Colors.success
        }
    }
}
