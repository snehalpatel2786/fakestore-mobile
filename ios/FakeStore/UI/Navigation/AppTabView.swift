import SwiftUI

struct AppTabView: View {
    let productRepository: ProductRepository
    let cartRepository: CartRepository
    let favoriteRepository: FavoriteRepository
    let authRepository: AuthRepository
    let orderRepository: OrderRepository

    var body: some View {
        TabView {
            HomeView(
                productRepository: productRepository,
                favoriteRepository: favoriteRepository
            )
            .tabItem {
                Label("Home", systemImage: "house")
            }
            .accessibilityIdentifier("tab_home")

            SearchView(
                productRepository: productRepository,
                favoriteRepository: favoriteRepository
            )
            .tabItem {
                Label("Search", systemImage: "magnifyingglass")
            }
            .accessibilityIdentifier("tab_search")

            FavoritesView(
                productRepository: productRepository,
                favoriteRepository: favoriteRepository
            )
            .tabItem {
                Label("Favorites", systemImage: "heart")
            }
            .accessibilityIdentifier("tab_favorites")

            AskAIView(
                productRepository: productRepository,
                favoriteRepository: favoriteRepository
            )
            .tabItem {
                Label("Ask AI", systemImage: "sparkles")
            }
            .accessibilityIdentifier("tab_ask_ai")

            CartView(orderRepository: orderRepository)
                .tabItem {
                    Label("Cart", systemImage: "cart")
                }
                .badge(cartRepository.itemCount)
                .accessibilityIdentifier("tab_cart")

            ProfileView(
                authRepository: authRepository,
                orderRepository: orderRepository
            )
            .tabItem {
                Label("Profile", systemImage: "person")
            }
            .accessibilityIdentifier("tab_profile")
        }
        .accessibilityIdentifier("app_tab_view")
    }
}
