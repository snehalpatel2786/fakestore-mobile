import XCTest

class CheckoutPageObject {
    private let app: XCUIApplication

    init(app: XCUIApplication) {
        self.app = app
    }

    func assertScreenVisible() {
        XCTAssertTrue(app.otherElements["checkout_total"].waitForExistence(timeout: 5))
    }

    func enterStreet(_ street: String) {
        let field = app.textFields["checkout_address_street"]
        field.tap()
        field.typeText(street)
    }

    func enterCity(_ city: String) {
        let field = app.textFields["checkout_address_city"]
        field.tap()
        field.typeText(city)
    }

    func enterZip(_ zip: String) {
        let field = app.textFields["checkout_address_zip"]
        field.tap()
        field.typeText(zip)
    }

    func enterPhone(_ phone: String) {
        let field = app.textFields["checkout_phone"]
        field.tap()
        field.typeText(phone)
    }

    func togglePaymentMethod() {
        app.switches["checkout_payment_toggle"].tap()
    }

    func tapPlaceOrder() {
        app.buttons["checkout_place_order_button"].tap()
    }

    func assertSuccessVisible() {
        XCTAssertTrue(app.buttons["checkout_success_ok_button"].waitForExistence(timeout: 10))
    }

    func tapOkOnSuccess() {
        app.buttons["checkout_success_ok_button"].tap()
    }

    func assertErrorVisible() {
        XCTAssertTrue(app.staticTexts["checkout_error_message"].waitForExistence(timeout: 5))
    }

    func fillShippingForm(street: String, city: String, zip: String, phone: String) {
        enterStreet(street)
        enterCity(city)
        enterZip(zip)
        enterPhone(phone)
    }
}
