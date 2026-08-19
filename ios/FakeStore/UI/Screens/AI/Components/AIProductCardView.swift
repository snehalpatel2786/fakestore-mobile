import SwiftUI

struct AIProductCardView: View {
    let product: Product
    let onAddToCart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            AsyncCachedImage(url: product.imageUrl, width: 80, height: 80)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppTheme.Spacing.sm)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small))

            Text(product.title)
                .font(AppTheme.Fonts.caption)
                .foregroundStyle(AppTheme.Colors.label)
                .lineLimit(2)
                .frame(height: 34, alignment: .top)

            HStack {
                Text(product.price.currencyFormatted)
                    .font(AppTheme.Fonts.headline)
                    .foregroundStyle(AppTheme.Colors.primary)
                Spacer()
                RatingView(rating: product.ratingValue, count: product.ratingCount, showCount: false)
            }

            Button {
                onAddToCart()
            } label: {
                Label("Add to Cart", systemImage: "cart.badge.plus")
                    .font(.caption.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppTheme.Spacing.xs)
                    .background(AppTheme.Colors.primary)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small))
            }
            .accessibilityIdentifier("ai_add_to_cart_\(product.id)")
        }
        .padding(AppTheme.Spacing.md)
        .frame(width: 170)
        .background(AppTheme.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium))
        .accessibilityIdentifier("ai_product_card_\(product.id)")
    }
}

struct AIProductCarouselView: View {
    let products: [Product]
    let onAddToCart: (Product) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.md) {
                ForEach(products.prefix(6)) { product in
                    AIProductCardView(product: product) {
                        onAddToCart(product)
                    }
                }
            }
            .padding(.horizontal, AppTheme.Spacing.xs)
        }
        .accessibilityIdentifier("ai_product_carousel")
    }
}
