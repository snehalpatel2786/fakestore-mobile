import XCTest

class CartPageObject {
    private let app: XCUIApplication

    init(app: XCUIApplication) {
        self.app = app
    }

    func assertEmptyState() {
        XCTAssertTrue(app.otherElements["cart_empty_state"].waitForExistence(timeout: 5))
    }

    func assertItemListVisible() {
        XCTAssertTrue(app.otherElements["cart_item_list"].waitForExistence(timeout: 5))
    }

    func assertItemVisible(id: String) {
        XCTAssertTrue(app.otherElements["cart_item_\(id)"].exists)
    }

    func deleteItem(id: String) {
        app.buttons["cart_item_delete_\(id)"].tap()
    }

    func assertSubtotalVisible() {
        XCTAssertTrue(app.staticTexts["cart_subtotal_text"].exists)
    }

    func tapCheckout() {
        app.buttons["cart_checkout_button"].tap()
    }
}
