import XCTest

final class LoginFlowUITests: XCTestCase {
    var app: XCUIApplication!
    var tabBar: TabBarPageObject!
    var login: LoginPageObject!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
        tabBar = TabBarPageObject(app: app)
        login = LoginPageObject(app: app)
    }

    func testProfileTab_showsLoginButton_whenNotLoggedIn() {
        tabBar.tapProfile()
        XCTAssertTrue(app.buttons["profile_login_button"].waitForExistence(timeout: 3))
    }

    func testTapLogin_showsLoginScreen() {
        tabBar.tapProfile()
        app.buttons["profile_login_button"].tap()
        login.assertScreenVisible()
    }

    func testLoginWithDemoCredentials_showsProfile() {
        tabBar.tapProfile()
        app.buttons["profile_login_button"].tap()
        login.tapDemoCredentials()
        login.tapLogin()

        XCTAssertTrue(app.staticTexts["profile_user_name"].waitForExistence(timeout: 10))
    }

    func testLoginWithInvalidCredentials_showsError() {
        tabBar.tapProfile()
        app.buttons["profile_login_button"].tap()
        login.login(username: "invalid", password: "wrong")

        login.assertErrorVisible()
    }

    func testTapRegister_navigatesToRegisterScreen() {
        tabBar.tapProfile()
        app.buttons["profile_login_button"].tap()
        login.tapRegisterLink()

        XCTAssertTrue(app.buttons["register_button"].waitForExistence(timeout: 3))
    }

    func testLogout_returnsToLoginPrompt() {
        // Login first
        tabBar.tapProfile()
        app.buttons["profile_login_button"].tap()
        login.tapDemoCredentials()
        login.tapLogin()

        XCTAssertTrue(app.staticTexts["profile_user_name"].waitForExistence(timeout: 10))

        // Logout
        app.buttons["profile_logout_button"].tap()
        XCTAssertTrue(app.buttons["profile_login_button"].waitForExistence(timeout: 3))
    }
}
