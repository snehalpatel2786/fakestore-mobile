import SwiftUI

struct CartItemRowView: View {
    let item: CartItem
    let onQuantityChange: (Int) -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            AsyncImage(url: URL(string: item.product.imageUrl)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                case .failure:
                    Image(systemName: "photo")
                        .foregroundStyle(AppTheme.Colors.secondaryLabel)
                case .empty:
                    ProgressView()
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 80, height: 80)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small))
            .accessibilityIdentifier("cart_item_image_\(item.id)")

            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text(item.product.title)
                    .font(AppTheme.Fonts.subheadline)
                    .lineLimit(2)
                    .accessibilityIdentifier("cart_item_title_\(item.id)")

                Text(item.product.price.currencyFormatted)
                    .font(AppTheme.Fonts.headline)
                    .foregroundStyle(AppTheme.Colors.primary)
                    .accessibilityIdentifier("cart_item_price_\(item.id)")

                HStack {
                    QuantityStepperView(
                        quantity: item.quantity,
                        onQuantityChange: onQuantityChange
                    )
                    .accessibilityIdentifier("cart_item_stepper_\(item.id)")

                    Spacer()

                    Text(item.subtotal.currencyFormatted)
                        .font(AppTheme.Fonts.body)
                        .foregroundStyle(AppTheme.Colors.secondaryLabel)
                        .accessibilityIdentifier("cart_item_subtotal_\(item.id)")
                }
            }

            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundStyle(AppTheme.Colors.destructive)
            }
            .accessibilityIdentifier("cart_item_delete_\(item.id)")
        }
        .padding(.vertical, AppTheme.Spacing.sm)
        .accessibilityIdentifier("cart_item_\(item.id)")
    }
}
