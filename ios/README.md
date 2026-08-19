# FakeStore iOS App

A complete iOS e-commerce app built with SwiftUI, SwiftData, and async/await networking. Uses the [Fake Store API](https://fakestoreapi.com) for product data. Designed as a test target for BrowserStack App Automate -- every interactive element has an `.accessibilityIdentifier()`.

## Requirements

- Xcode 15.0+
- iOS 17.0+
- Swift 5.9+
- No external dependencies (uses only Apple frameworks)

## Project Setup

Since Xcode project files (.xcodeproj) are binary and cannot be created programmatically, follow these steps to set up the project:

### Step 1: Create the Xcode Project

1. Open Xcode
2. File > New > Project
3. Choose **iOS > App**
4. Configure:
   - Product Name: **FakeStore**
   - Team: (your team)
   - Organization Identifier: **com.fakestore**
   - Bundle Identifier: **com.fakestore.app**
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **SwiftData**
   - Check "Include Tests" if desired
5. Save the project inside the `ios/` directory (so it sits alongside the `FakeStore/` source folder)

### Step 2: Replace Generated Files

1. In Xcode's Project Navigator, delete the auto-generated Swift files (FakeStoreApp.swift, ContentView.swift, Item.swift if present)
2. Right-click on the FakeStore group > **Add Files to "FakeStore"**
3. Navigate to `ios/FakeStore/` and select all folders and files
4. Make sure **"Create groups"** is selected (not "Create folder references")
5. Click **Add**

### Step 3: Configure Build Settings

1. Select the FakeStore target > General tab
2. Set Minimum Deployments to **iOS 17.0**
3. No additional frameworks are needed -- the app uses only:
   - SwiftUI
   - SwiftData
   - Foundation
   - Security (for Keychain)

### Step 4: Build and Run

1. Select a simulator (iPhone 15 or later recommended)
2. Press Cmd+R to build and run

## Architecture

```
FakeStore/
  FakeStoreApp.swift          -- @main App entry with ModelContainer
  ContentView.swift            -- Root view with repository setup

  Data/
    Network/
      APIClient.swift          -- Actor-based URLSession networking
      APIEndpoint.swift        -- API endpoint definitions
      APIError.swift           -- Error types
      DTOs/                    -- Codable data transfer objects
    Persistence/
      FavoriteItem.swift       -- SwiftData model for favorites
      OrderRecord.swift        -- SwiftData model for orders
    Repositories/
      ProductRepository.swift  -- Product fetching and caching
      CartRepository.swift     -- In-memory cart management
      AuthRepository.swift     -- Authentication with Keychain
      FavoriteRepository.swift -- SwiftData-backed favorites
      OrderRepository.swift    -- SwiftData-backed orders

  Domain/
    Models/
      Product.swift            -- Product domain model
      CartItem.swift           -- Cart item model
      User.swift               -- User model
      Order.swift              -- Order model with status enum

  UI/
    Theme/
      AppTheme.swift           -- Colors, fonts, spacing constants
    Navigation/
      AppTabView.swift         -- 5-tab navigation (Home, Search, Favorites, Cart, Profile)
    Components/
      ProductCardView.swift    -- Reusable product card
      CartItemRowView.swift    -- Cart item row
      QuantityStepperView.swift -- +/- quantity control
      RatingView.swift         -- Star rating display
      CategoryChipView.swift   -- Category filter chip
      AsyncCachedImage.swift   -- AsyncImage wrapper
      SearchBarView.swift      -- Search input field
    Screens/
      Home/                    -- Product grid with categories
      ProductDetail/           -- Full product view with cart actions
      Cart/                    -- Shopping cart with checkout
      Checkout/                -- Address form and order placement
      Auth/                    -- Login and registration
      Search/                  -- Product search and filtering
      Favorites/               -- Saved products
      Orders/                  -- Order history
      Profile/                 -- User account management

  Utilities/
    KeychainHelper.swift       -- Security framework wrapper
    Extensions.swift           -- Currency and date formatting
    Constants.swift            -- API URLs and demo credentials
```

## Demo Credentials

For testing the login flow:
- Username: `mor_2314`
- Password: `83r5^_`

A "Use Demo Credentials" button is available on the login screen.

## Accessibility Identifiers

Every interactive element has an `.accessibilityIdentifier()` for automated testing. Key patterns:

| Screen | Pattern | Examples |
|--------|---------|----------|
| Home | `home_*` | `home_product_card_1`, `home_category_chip_electronics` |
| Product Detail | `detail_*` | `detail_add_to_cart_button`, `detail_favorite_button` |
| Cart | `cart_*` | `cart_item_list`, `cart_checkout_button`, `cart_empty_state` |
| Checkout | `checkout_*` | `checkout_address_street`, `checkout_place_order_button` |
| Login | `login_*` | `login_username_field`, `login_button` |
| Register | `register_*` | `register_firstname_field`, `register_button` |
| Search | `search_*` | `search_field`, `search_results_grid` |
| Favorites | `favorites_*` | `favorites_grid`, `favorites_empty_state` |
| Orders | `order*` | `orders_list`, `order_item_{id}`, `order_status_badge` |
| Profile | `profile_*` | `profile_login_button`, `profile_logout_button` |
| Tabs | `tab_*` | `tab_home`, `tab_cart`, `tab_profile` |
| Components | varies | `product_card_{id}`, `quantity_stepper`, `rating_view` |

## API

The app uses [Fake Store API](https://fakestoreapi.com):
- `GET /products` -- All products
- `GET /products/{id}` -- Single product
- `GET /products/categories` -- Category list
- `GET /products/category/{name}` -- Products by category
- `POST /auth/login` -- Authentication
- `GET /users/{id}` -- User data
- `POST /users` -- Registration

Cart, favorites, orders, and payment are managed locally (in-memory or SwiftData).

## Key Design Decisions

- **@Observable** (Swift 5.9+) instead of ObservableObject for simpler reactive state
- **SwiftData** for persistent storage (favorites and orders)
- **Actor-based APIClient** for thread-safe networking
- **Keychain** for secure token storage
- **No external dependencies** -- only Apple frameworks
- **In-memory cart** via environment injection for cross-view access
