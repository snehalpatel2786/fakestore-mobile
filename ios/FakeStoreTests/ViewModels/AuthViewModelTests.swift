import XCTest
@testable import FakeStore

final class AuthViewModelTests: XCTestCase {
    var sut: AuthViewModel!
    var mockAuthRepo: MockAuthRepository!

    override func setUp() {
        super.setUp()
        mockAuthRepo = MockAuthRepository()
        sut = AuthViewModel(authRepository: mockAuthRepo)
    }

    override func tearDown() {
        sut = nil
        mockAuthRepo = nil
        super.tearDown()
    }

    // MARK: - Initial State

    func testInitialState() {
        XCTAssertTrue(sut.loginUsername.isEmpty)
        XCTAssertTrue(sut.loginPassword.isEmpty)
        XCTAssertFalse(sut.isLoggedIn)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.errorMessage)
    }

    // MARK: - Form Validation

    func testIsLoginFormValid_emptyFields_returnsFalse() {
        XCTAssertFalse(sut.isLoginFormValid)
    }

    func testIsLoginFormValid_withValues_returnsTrue() {
        sut.loginUsername = "user"
        sut.loginPassword = "pass"

        XCTAssertTrue(sut.isLoginFormValid)
    }

    func testIsLoginFormValid_whitespaceOnly_returnsFalse() {
        sut.loginUsername = "   "
        sut.loginPassword = "pass"

        XCTAssertFalse(sut.isLoginFormValid)
    }

    func testIsRegisterFormValid_allFieldsFilled_returnsTrue() {
        sut.registerFirstName = "John"
        sut.registerLastName = "Doe"
        sut.registerEmail = "john@example.com"
        sut.registerUsername = "johnd"
        sut.registerPassword = "password"
        sut.registerPhone = "555-0000"

        XCTAssertTrue(sut.isRegisterFormValid)
    }

    func testIsRegisterFormValid_missingField_returnsFalse() {
        sut.registerFirstName = "John"
        sut.registerLastName = "Doe"
        sut.registerEmail = "john@example.com"
        sut.registerUsername = "johnd"
        sut.registerPassword = "password"
        // phone is empty

        XCTAssertFalse(sut.isRegisterFormValid)
    }

    // MARK: - Login

    func testLogin_success_returnsTrue() async {
        sut.loginUsername = "testuser"
        sut.loginPassword = "testpass"
        mockAuthRepo.stubbedLoginResult = true

        let result = await sut.login()

        XCTAssertTrue(result)
        XCTAssertEqual(mockAuthRepo.loginCallCount, 1)
        XCTAssertEqual(mockAuthRepo.lastLoginUsername, "testuser")
        XCTAssertEqual(mockAuthRepo.lastLoginPassword, "testpass")
    }

    func testLogin_failure_returnsFalse() async {
        mockAuthRepo.stubbedLoginResult = false

        let result = await sut.login()

        XCTAssertFalse(result)
    }

    // MARK: - Register

    func testRegister_success() async {
        sut.registerFirstName = "John"
        sut.registerLastName = "Doe"
        sut.registerEmail = "john@test.com"
        sut.registerUsername = "johnd"
        sut.registerPassword = "pass"
        sut.registerPhone = "555-1234"

        let result = await sut.register()

        XCTAssertTrue(result)
        XCTAssertEqual(mockAuthRepo.registerCallCount, 1)
    }

    // MARK: - Fill Demo Credentials

    func testFillDemoCredentials_setsFields() {
        sut.fillDemoCredentials()

        XCTAssertEqual(sut.loginUsername, Constants.DemoCredentials.username)
        XCTAssertEqual(sut.loginPassword, Constants.DemoCredentials.password)
    }

    // MARK: - Delegated Properties

    func testIsLoggedIn_delegatesToRepository() {
        XCTAssertFalse(sut.isLoggedIn)

        mockAuthRepo.currentUser = ProductFixtures.sampleUser
        XCTAssertTrue(sut.isLoggedIn)
    }

    func testIsLoading_delegatesToRepository() {
        XCTAssertFalse(sut.isLoading)

        mockAuthRepo.isLoading = true
        XCTAssertTrue(sut.isLoading)
    }

    func testErrorMessage_delegatesToRepository() {
        XCTAssertNil(sut.errorMessage)

        mockAuthRepo.errorMessage = "Auth failed"
        XCTAssertEqual(sut.errorMessage, "Auth failed")
    }
}
