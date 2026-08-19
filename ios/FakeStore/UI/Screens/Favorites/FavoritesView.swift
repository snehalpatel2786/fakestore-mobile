import SwiftUI

struct FavoritesView: View {
    @State private var viewModel: FavoritesViewModel
    @Environment(CartRepository.self) private var cartRepository
    private let favoriteRepository: FavoriteRepository

    private let columns = [
        GridItem(.flexible(), spacing: AppTheme.Spacing.md),
        GridItem(.flexible(), spacing: AppTheme.Spacing.md)
    ]

    init(productRepository: ProductRepository, favoriteRepository: FavoriteRepository) {
        self._viewModel = State(initialValue: FavoritesViewModel(
            productRepository: productRepository,
            favoriteRepository: favoriteRepository
        ))
        self.favoriteRepository = favoriteRepository
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isEmpty {
                    VStack(spacing: AppTheme.Spacing.lg) {
                        Image(systemName: "heart.slash")
                            .font(.system(size: 60))
                            .foregroundStyle(AppTheme.Colors.secondaryLabel)

                        Text("No Favorites Yet")
                            .font(AppTheme.Fonts.title)
                            .foregroundStyle(AppTheme.Colors.label)

                        Text("Tap the heart icon on products to add them to your favorites")
                            .font(AppTheme.Fonts.body)
                            .foregroundStyle(AppTheme.Colors.secondaryLabel)
                            .multilineTextAlignment(.center)
                    }
                    .padding(AppTheme.Spacing.xxxl)
                    .accessibilityIdentifier("favorites_empty_state")
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: AppTheme.Spacing.md) {
                            ForEach(viewModel.favoriteProducts) { product in
                                NavigationLink(value: product) {
                                    ProductCardView(
                                        product: product,
                                        isFavorite: viewModel.isFavorite(productId: product.id),
                                        onFavoriteTap: {
                                            viewModel.toggleFavorite(productId: product.id)
                                        }
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(AppTheme.Spacing.lg)
                        .accessibilityIdentifier("favorites_grid")
                    }
                }
            }
            .navigationTitle("Favorites")
            .navigationDestination(for: Product.self) { product in
                ProductDetailView(
                    product: product,
                    cartRepository: cartRepository,
                    favoriteRepository: favoriteRepository
                )
            }
        }
    }
}
