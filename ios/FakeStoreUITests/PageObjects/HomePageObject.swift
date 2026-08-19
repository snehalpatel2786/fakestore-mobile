import XCTest

class HomePageObject {
    private let app: XCUIApplication

    init(app: XCUIApplication) {
        self.app = app
    }

    func waitForProducts(timeout: TimeInterval = 10) {
        let firstProduct = app.otherElements["home_product_card_1"]
        XCTAssertTrue(firstProduct.waitForExistence(timeout: timeout), "Products did not load")
    }

    func tapProduct(id: Int) {
        app.otherElements["home_product_card_\(id)"].tap()
    }

    func tapCategoryChip(_ category: String) {
        app.buttons["home_category_chip_\(category)"].tap()
    }

    func tapAllCategory() {
        app.buttons["home_category_chip_all"].tap()
    }

    func toggleFavorite(productId: Int) {
        app.buttons["product_card_favorite_\(productId)"].tap()
    }

    func assertProductVisible(id: Int) {
        XCTAssertTrue(app.otherElements["home_product_card_\(id)"].exists)
    }

    func assertLoadingVisible() {
        XCTAssertTrue(app.otherElements["app_loading"].exists)
    }
}
