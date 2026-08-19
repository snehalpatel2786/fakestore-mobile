import SwiftUI

struct SearchView: View {
    @State private var viewModel: SearchViewModel
    @Environment(CartRepository.self) private var cartRepository
    var favoriteRepository: FavoriteRepository

    private let columns = [
        GridItem(.flexible(), spacing: AppTheme.Spacing.md),
        GridItem(.flexible(), spacing: AppTheme.Spacing.md)
    ]

    init(productRepository: ProductRepository, favoriteRepository: FavoriteRepository) {
        self._viewModel = State(initialValue: SearchViewModel(productRepository: productRepository))
        self.favoriteRepository = favoriteRepository
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.Spacing.md) {
                    // Search bar
                    SearchBarView(
                        text: $viewModel.searchText,
                        placeholder: "Search products...",
                        onClear: { viewModel.clearSearch() }
                    )
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .accessibilityIdentifier("search_field")

                    // Category chips
                    if !viewModel.categories.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: AppTheme.Spacing.sm) {
                                ForEach(viewModel.categories, id: \.self) { category in
                                    CategoryChipView(
                                        name: category,
                                        isSelected: viewModel.selectedCategory == category
                                    ) {
                                        viewModel.selectCategory(category)
                                    }
                                    .accessibilityIdentifier("search_category_chip_\(category)")
                                }
                            }
                            .padding(.horizontal, AppTheme.Spacing.lg)
                        }
                    }

                    // Clear button
                    if !viewModel.searchText.isEmpty || viewModel.selectedCategory != nil {
                        HStack {
                            Spacer()
                            Button("Clear All") {
                                viewModel.clearSearch()
                            }
                            .font(AppTheme.Fonts.subheadline)
                            .foregroundStyle(AppTheme.Colors.primary)
                            .accessibilityIdentifier("search_clear_button")
                        }
                        .padding(.horizontal, AppTheme.Spacing.lg)
                    }

                    // Results
                    if viewModel.filteredProducts.isEmpty && (!viewModel.searchText.isEmpty || viewModel.selectedCategory != nil) {
                        VStack(spacing: AppTheme.Spacing.md) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 50))
                                .foregroundStyle(AppTheme.Colors.secondaryLabel)
                            Text("No products found")
                                .font(AppTheme.Fonts.title)
                            Text("Try a different search term or category")
                                .font(AppTheme.Fonts.body)
                                .foregroundStyle(AppTheme.Colors.secondaryLabel)
                        }
                        .padding(.top, AppTheme.Spacing.xxxl)
                        .accessibilityIdentifier("search_empty_state")
                    } else {
                        LazyVGrid(columns: columns, spacing: AppTheme.Spacing.md) {
                            ForEach(viewModel.filteredProducts) { product in
                                NavigationLink(value: product) {
                                    ProductCardView(
                                        product: product,
                                        isFavorite: favoriteRepository.isFavorite(productId: product.id),
                                        onFavoriteTap: {
                                            favoriteRepository.toggleFavorite(productId: product.id)
                                        }
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, AppTheme.Spacing.lg)
                        .accessibilityIdentifier("search_results_grid")
                    }
                }
                .padding(.vertical, AppTheme.Spacing.md)
            }
            .navigationTitle("Search")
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
