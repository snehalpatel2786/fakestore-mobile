import SwiftUI
import SwiftData

@main
struct FakeStoreApp: App {
    @State private var cartRepository = CartRepository()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            FavoriteItem.self,
            OrderRecord.self
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {
            return try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(cartRepository)
        }
        .modelContainer(sharedModelContainer)
    }
}
