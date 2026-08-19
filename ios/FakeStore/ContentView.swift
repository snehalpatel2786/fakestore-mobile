import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(CartRepository.self) private var cartRepository

    @State private var productRepository = ProductRepository()
    @State private var authRepository = AuthRepository()
    @State private var favoriteRepository: FavoriteRepository?
    @State private var orderRepository: OrderRepository?

    var body: some View {
        Group {
            if let favoriteRepo = favoriteRepository,
               let orderRepo = orderRepository {
                AppTabView(
                    productRepository: productRepository,
                    cartRepository: cartRepository,
                    favoriteRepository: favoriteRepo,
                    authRepository: authRepository,
                    orderRepository: orderRepo
                )
            } else {
                ProgressView("Loading...")
                    .accessibilityIdentifier("app_loading")
            }
        }
        .onAppear {
            if favoriteRepository == nil {
                favoriteRepository = FavoriteRepository(modelContext: modelContext)
            }
            if orderRepository == nil {
                orderRepository = OrderRepository(modelContext: modelContext)
            }
        }
    }
}
