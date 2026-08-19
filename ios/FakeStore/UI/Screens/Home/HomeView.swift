import SwiftUI

struct HomeView: View {
    @State private var viewModel: HomeViewModel
    @Environment(CartRepository.self) private var cartRepository
    var favoriteRepository: FavoriteRepository

    private let columns = [
        GridItem(.flexible(), spacing: AppTheme.Spacing.md),
        GridItem(.flexible(), spacing: AppTheme.Spacing.md)
    ]

    init(productRepository: ProductRepository, favoriteRepository: FavoriteRepository) {
        self._viewModel = State(initialValue: HomeViewModel(productRepository: productRepository))
        self.favoriteRepository = favoriteRepository
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
                    // Category chips
                    if !viewModel.categories.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: AppTheme.Spacing.sm) {
                                CategoryChipView(
                                    name: "All",
                                    isSelected: viewModel.selectedCategory == nil
                                ) {
                                    viewModel.selectCategory(nil)
                                }
                                .accessibilityIdentifier("home_category_chip_all")

                                ForEach(viewModel.categories, id: \.self) { category in
                                    CategoryChipView(
                                        name: category,
                                        isSelected: viewModel.selectedCategory == category
                                    ) {
                                        viewModel.selectCategory(category)
                                    }
                                    .accessibilityIdentifier("home_category_chip_\(category)")
                                }
                            }
                            .padding(.horizontal, AppTheme.Spacing.lg)
                        }
                    }

                    // Product grid
                    if viewModel.isLoading {
                        HStack {
                            Spacer()
                            ProgressView("Loading products...")
                            Spacer()
                        }
                        .padding(.top, AppTheme.Spacing.xxxl)
                    } else if let error = viewModel.errorMessage {
                        VStack(spacing: AppTheme.Spacing.md) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.largeTitle)
                                .foregroundStyle(AppTheme.Colors.warning)
                            Text(error)
                                .font(AppTheme.Fonts.body)
                                .foregroundStyle(AppTheme.Colors.secondaryLabel)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, AppTheme.Spacing.xxxl)
                    } else {
                        LazyVGrid(columns: columns, spacing: AppTheme.Spacing.md) {
                            ForEach(viewModel.products) { product in
                                NavigationLink(value: product) {
                                    ProductCardView(
                                        product: product,
                                        isFavorite: favoriteRepository.isFavorite(productId: product.id),
                                        onFavoriteTap: {
                                            favoriteRepository.toggleFavorite(productId: product.id)
                                        }
                                    )
                                    .accessibilityIdentifier("home_product_card_\(product.id)")
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, AppTheme.Spacing.lg)
                        .accessibilityIdentifier("home_product_grid")
                    }
                }
                .padding(.vertical, AppTheme.Spacing.md)
            }
            .navigationTitle("FakeStore")
            .refreshable {
                await viewModel.refresh()
            }
            .task {
                await viewModel.loadData()
            }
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
