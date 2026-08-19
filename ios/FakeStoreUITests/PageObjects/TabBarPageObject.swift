import XCTest

class TabBarPageObject {
    private let app: XCUIApplication

    init(app: XCUIApplication) {
        self.app = app
    }

    func tapHome() {
        app.buttons["tab_home"].tap()
    }

    func tapSearch() {
        app.buttons["tab_search"].tap()
    }

    func tapFavorites() {
        app.buttons["tab_favorites"].tap()
    }

    func tapCart() {
        app.buttons["tab_cart"].tap()
    }

    func tapProfile() {
        app.buttons["tab_profile"].tap()
    }

    func assertTabBarExists() {
        XCTAssertTrue(app.otherElements["app_tab_view"].waitForExistence(timeout: 5))
    }
}
