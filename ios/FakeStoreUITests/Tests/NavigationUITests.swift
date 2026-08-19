import XCTest

final class NavigationUITests: XCTestCase {
    var app: XCUIApplication!
    var tabBar: TabBarPageObject!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
        tabBar = TabBarPageObject(app: app)
    }

    func testTabBar_existsOnLaunch() {
        tabBar.assertTabBarExists()
    }

    func testTapSearchTab_showsSearchField() {
        tabBar.tapSearch()
        XCTAssertTrue(app.textFields["search_text_field"].waitForExistence(timeout: 3))
    }

    func testTapCartTab_showsCartScreen() {
        tabBar.tapCart()
        XCTAssertTrue(app.otherElements["cart_empty_state"].waitForExistence(timeout: 3))
    }

    func testTapProfileTab_showsProfileScreen() {
        tabBar.tapProfile()
        XCTAssertTrue(app.buttons["profile_login_button"].waitForExistence(timeout: 3))
    }

    func testTapFavoritesTab_showsFavoritesScreen() {
        tabBar.tapFavorites()
        XCTAssertTrue(app.otherElements["favorites_empty_state"].waitForExistence(timeout: 3))
    }

    func testTapHomeTab_returnsToHome() {
        tabBar.tapCart()
        tabBar.tapHome()
        let home = HomePageObject(app: app)
        home.waitForProducts()
    }
}
