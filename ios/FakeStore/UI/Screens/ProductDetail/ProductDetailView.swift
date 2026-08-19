import SwiftUI

struct ProductDetailView: View {
    @State private var viewModel: ProductDetailViewModel

    init(product: Product, cartRepository: CartRepository, favoriteRepository: FavoriteRepository) {
        self._viewModel = State(initialValue: ProductDetailViewModel(
            product: product,
            cartRepository: cartRepository,
            favoriteRepository: favoriteRepository
        ))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
                // Hero Image
                AsyncImage(url: URL(string: viewModel.product.imageUrl)) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    case .failure:
                        Image(systemName: "photo")
                            .font(.system(size: 60))
                            .foregroundStyle(AppTheme.Colors.secondaryLabel)
                    case .empty:
                        ProgressView()
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 300)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.large))
                .accessibilityIdentifier("detail_image")

                VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                    // Category
                    Text(viewModel.product.category.capitalized)
                        .font(AppTheme.Fonts.caption)
                        .foregroundStyle(AppTheme.Colors.secondary)
                        .padding(.horizontal, AppTheme.Spacing.sm)
                        .padding(.vertical, AppTheme.Spacing.xs)
                        .background(AppTheme.Colors.secondary.opacity(0.1))
                        .clipShape(Capsule())
                        .accessibilityIdentifier("detail_category")

                    // Title
                    Text(viewModel.product.title)
                        .font(AppTheme.Fonts.title)
                        .foregroundStyle(AppTheme.Colors.label)
                        .accessibilityIdentifier("detail_title")

                    // Price & Rating
                    HStack {
                        Text(viewModel.product.price.currencyFormatted)
                            .font(.title.bold())
                            .foregroundStyle(AppTheme.Colors.primary)
                            .accessibilityIdentifier("detail_price")

                        Spacer()

                        RatingView(rating: viewModel.product.ratingValue, count: viewModel.product.ratingCount)
                            .accessibilityIdentifier("detail_rating")
                    }

                    Divider()

                    // Description
                    Text("Description")
                        .font(AppTheme.Fonts.headline)

                    Text(viewModel.product.description)
                        .font(AppTheme.Fonts.body)
                        .foregroundStyle(AppTheme.Colors.secondaryLabel)
                        .accessibilityIdentifier("detail_description")

                    Divider()

                    // Cart Section
                    if viewModel.isInCart {
                        VStack(spacing: AppTheme.Spacing.md) {
                            HStack {
                                Text("In Cart")
                                    .font(AppTheme.Fonts.headline)
                                    .foregroundStyle(AppTheme.Colors.success)

                                Spacer()

                                QuantityStepperView(
                                    quantity: viewModel.currentQuantity,
                                    onQuantityChange: { viewModel.updateQuantity($0) }
                                )
                                .accessibilityIdentifier("detail_quantity_stepper")
                            }

                            Button(role: .destructive) {
                                viewModel.removeFromCart()
                            } label: {
                                Label("Remove from Cart", systemImage: "trash")
                                    .frame(maxWidth: .infinity)
                                    .padding(AppTheme.Spacing.md)
                                    .background(AppTheme.Colors.destructive.opacity(0.1))
                                    .foregroundStyle(AppTheme.Colors.destructive)
                                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium))
                            }
                            .accessibilityIdentifier("detail_remove_from_cart_button")
                        }
                    } else {
                        Button {
                            viewModel.addToCart()
                        } label: {
                            Label("Add to Cart", systemImage: "cart.badge.plus")
                                .font(AppTheme.Fonts.headline)
                                .frame(maxWidth: .infinity)
                                .padding(AppTheme.Spacing.md)
                                .background(AppTheme.Colors.primary)
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium))
                        }
                        .accessibilityIdentifier("detail_add_to_cart_button")
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
            }
            .padding(.bottom, AppTheme.Spacing.xxxl)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    viewModel.toggleFavorite()
                } label: {
                    Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(viewModel.isFavorite ? .red : AppTheme.Colors.label)
                }
                .accessibilityIdentifier("detail_favorite_button")
            }
        }
        .alert("Added to Cart", isPresented: $viewModel.showAddedToCartAlert) {
            Button("OK", role: .cancel) { }
                .accessibilityIdentifier("detail_cart_alert_ok")
        } message: {
            Text("\(viewModel.product.title) has been added to your cart.")
        }
    }
}
