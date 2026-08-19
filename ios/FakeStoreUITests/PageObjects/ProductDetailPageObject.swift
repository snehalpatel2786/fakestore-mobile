import XCTest

class ProductDetailPageObject {
    private let app: XCUIApplication

    init(app: XCUIApplication) {
        self.app = app
    }

    func assertScreenVisible() {
        XCTAssertTrue(app.staticTexts["detail_title"].waitForExistence(timeout: 5))
    }

    func assertPriceVisible() {
        XCTAssertTrue(app.staticTexts["detail_price"].exists)
    }

    func assertImageVisible() {
        XCTAssertTrue(app.images["detail_image"].exists)
    }

    func tapAddToCart() {
        app.buttons["detail_add_to_cart_button"].tap()
    }

    func tapRemoveFromCart() {
        app.buttons["detail_remove_from_cart_button"].tap()
    }

    func tapFavorite() {
        app.buttons["detail_favorite_button"].tap()
    }

    func increaseQuantity() {
        app.buttons["quantity_plus_button"].tap()
    }

    func decreaseQuantity() {
        app.buttons["quantity_minus_button"].tap()
    }

    func assertQuantity(_ value: String) {
        XCTAssertTrue(app.staticTexts["quantity_value"].label.contains(value))
    }

    func dismissCartAlert() {
        app.buttons["detail_cart_alert_ok"].tap()
    }

    func goBack() {
        app.navigationBars.buttons.firstMatch.tap()
    }
}
