import XCTest

final class CartFlowUITests: XCTestCase {
    var app: XCUIApplication!
    var home: HomePageObject!
    var detail: ProductDetailPageObject!
    var tabBar: TabBarPageObject!
    var cart: CartPageObject!
    var checkout: CheckoutPageObject!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
        home = HomePageObject(app: app)
        detail = ProductDetailPageObject(app: app)
        tabBar = TabBarPageObject(app: app)
        cart = CartPageObject(app: app)
        checkout = CheckoutPageObject(app: app)
    }

    func testEmptyCart_showsEmptyState() {
        tabBar.tapCart()
        cart.assertEmptyState()
    }

    func testAddProductToCart_showsInCart() {
        home.waitForProducts()
        home.tapProduct(id: 1)
        detail.tapAddToCart()
        detail.dismissCartAlert()
        detail.goBack()

        tabBar.tapCart()
        cart.assertItemListVisible()
    }

    func testRemoveFromCart_showsEmptyState() {
        // Add item first
        home.waitForProducts()
        home.tapProduct(id: 1)
        detail.tapAddToCart()
        detail.dismissCartAlert()
        detail.goBack()

        // Remove it
        tabBar.tapCart()
        cart.deleteItem(id: "1")
        cart.assertEmptyState()
    }

    func testFullCheckoutFlow() {
        // Add product
        home.waitForProducts()
        home.tapProduct(id: 1)
        detail.tapAddToCart()
        detail.dismissCartAlert()
        detail.goBack()

        // Go to cart and checkout
        tabBar.tapCart()
        cart.assertSubtotalVisible()
        cart.tapCheckout()

        // Fill form
        checkout.assertScreenVisible()
        checkout.fillShippingForm(
            street: "123 Test St",
            city: "San Francisco",
            zip: "94105",
            phone: "+14155551234"
        )

        // Place order
        checkout.tapPlaceOrder()
        checkout.assertSuccessVisible()
    }
}
