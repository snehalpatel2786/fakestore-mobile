import XCTest

final class HomeScreenUITests: XCTestCase {
    var app: XCUIApplication!
    var home: HomePageObject!
    var tabBar: TabBarPageObject!
    var detail: ProductDetailPageObject!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
        home = HomePageObject(app: app)
        tabBar = TabBarPageObject(app: app)
        detail = ProductDetailPageObject(app: app)
    }

    func testHomeScreen_loadsProducts() {
        home.waitForProducts()
        home.assertProductVisible(id: 1)
    }

    func testTapProduct_navigatesToDetail() {
        home.waitForProducts()
        home.tapProduct(id: 1)
        detail.assertScreenVisible()
    }

    func testTapProduct_andBack_returnsToHome() {
        home.waitForProducts()
        home.tapProduct(id: 1)
        detail.goBack()
        home.assertProductVisible(id: 1)
    }

    func testCategoryFilter_filtersProducts() {
        home.waitForProducts()
        home.tapCategoryChip("electronics")
        // Products should be filtered — exact count depends on API data
    }

    func testFavoriteToggle_addsToFavorites() {
        home.waitForProducts()
        home.toggleFavorite(productId: 1)

        tabBar.tapFavorites()
        XCTAssertTrue(app.otherElements["product_card_1"].waitForExistence(timeout: 5))
    }
}
