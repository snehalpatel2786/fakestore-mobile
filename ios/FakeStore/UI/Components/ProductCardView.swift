import SwiftUI

struct ProductCardView: View {
    let product: Product
    let isFavorite: Bool
    let onFavoriteTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            ZStack(alignment: .topTrailing) {
                AsyncImage(url: URL(string: product.imageUrl)) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    case .failure:
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundStyle(AppTheme.Colors.secondaryLabel)
                    case .empty:
                        ProgressView()
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(height: 150)
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small))

                Button(action: onFavoriteTap) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.title3)
                        .foregroundStyle(isFavorite ? .red : AppTheme.Colors.secondaryLabel)
                        .padding(AppTheme.Spacing.sm)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                }
                .accessibilityIdentifier("product_card_favorite_\(product.id)")
                .padding(AppTheme.Spacing.xs)
            }

            Text(product.title)
                .font(AppTheme.Fonts.subheadline)
                .foregroundStyle(AppTheme.Colors.label)
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            HStack {
                Text(product.price.currencyFormatted)
                    .font(AppTheme.Fonts.price)
                    .foregroundStyle(AppTheme.Colors.primary)

                Spacer()

                RatingView(rating: product.ratingValue, count: product.ratingCount)
            }
        }
        .padding(AppTheme.Spacing.sm)
        .background(AppTheme.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium))
        .shadow(color: AppTheme.Colors.cardShadow, radius: 4, x: 0, y: 2)
        .accessibilityIdentifier("product_card_\(product.id)")
    }
}
