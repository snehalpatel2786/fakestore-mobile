import XCTest

class LoginPageObject {
    private let app: XCUIApplication

    init(app: XCUIApplication) {
        self.app = app
    }

    func assertScreenVisible() {
        XCTAssertTrue(app.textFields["login_username_field"].waitForExistence(timeout: 5))
    }

    func enterUsername(_ username: String) {
        let field = app.textFields["login_username_field"]
        field.tap()
        field.typeText(username)
    }

    func enterPassword(_ password: String) {
        let field = app.secureTextFields["login_password_field"]
        field.tap()
        field.typeText(password)
    }

    func tapLogin() {
        app.buttons["login_button"].tap()
    }

    func tapDemoCredentials() {
        app.buttons["login_demo_button"].tap()
    }

    func tapRegisterLink() {
        app.buttons["login_register_link"].tap()
    }

    func assertErrorVisible() {
        XCTAssertTrue(app.staticTexts["login_error_message"].waitForExistence(timeout: 5))
    }

    func login(username: String, password: String) {
        enterUsername(username)
        enterPassword(password)
        tapLogin()
    }
}
