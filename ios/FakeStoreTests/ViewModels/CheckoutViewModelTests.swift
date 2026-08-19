import XCTest
@testable import FakeStore

final class CheckoutViewModelTests: XCTestCase {
    var sut: CheckoutViewModel!
    var mockCartRepo: MockCartRepository!
    var mockOrderRepo: MockOrderRepository!

    override func setUp() {
        super.setUp()
        mockCartRepo = MockCartRepository()
        mockOrderRepo = MockOrderRepository()
        sut = CheckoutViewModel(cartRepository: mockCartRepo, orderRepository: mockOrderRepo)
    }

    override func tearDown() {
        sut = nil
        mockCartRepo = nil
        mockOrderRepo = nil
        super.tearDown()
    }

    // MARK: - Initial State

    func testInitialState() {
        XCTAssertTrue(sut.street.isEmpty)
        XCTAssertTrue(sut.city.isEmpty)
        XCTAssertTrue(sut.zipCode.isEmpty)
        XCTAssertTrue(sut.phone.isEmpty)
        XCTAssertTrue(sut.payWithCard)
        XCTAssertFalse(sut.isProcessing)
        XCTAssertFalse(sut.showSuccessAlert)
        XCTAssertNil(sut.errorMessage)
        XCTAssertNil(sut.placedOrder)
    }

    // MARK: - Form Validation

    func testIsFormValid_emptyFields_returnsFalse() {
        XCTAssertFalse(sut.isFormValid)
    }

    func testIsFormValid_allFieldsFilled_returnsTrue() {
        sut.street = "123 Main St"
        sut.city = "New York"
        sut.zipCode = "10001"
        sut.phone = "555-1234"

        XCTAssertTrue(sut.isFormValid)
    }

    func testIsFormValid_whitespaceOnly_returnsFalse() {
        sut.street = "   "
        sut.city = "New York"
        sut.zipCode = "10001"
        sut.phone = "555-1234"

        XCTAssertFalse(sut.isFormValid)
    }

    // MARK: - Shipping Address

    func testShippingAddress_formatsCorrectly() {
        sut.street = "123 Main St"
        sut.city = "New York"
        sut.zipCode = "10001"

        XCTAssertEqual(sut.shippingAddress, "123 Main St, New York, 10001")
    }

    // MARK: - Delegated Properties

    func testItems_delegatesToCartRepository() {
        mockCartRepo.addItem(ProductFixtures.sampleProduct)

        XCTAssertEqual(sut.items.count, 1)
    }

    func testTotalAmount_delegatesToCartRepository() {
        mockCartRepo.addItem(ProductFixtures.sampleProduct, quantity: 2)

        XCTAssertEqual(sut.totalAmount, 59.98, accuracy: 0.001)
    }

    // MARK: - Place Order

    func testPlaceOrder_invalidForm_setsError() async {
        await sut.placeOrder()

        XCTAssertEqual(sut.errorMessage, "Please fill in all address fields")
        XCTAssertEqual(mockOrderRepo.placeOrderCallCount, 0)
    }

    func testPlaceOrder_success_clearsCartAndShowsAlert() async {
        sut.street = "123 Main St"
        sut.city = "New York"
        sut.zipCode = "10001"
        sut.phone = "555-1234"
        mockCartRepo.addItem(ProductFixtures.sampleProduct)

        await sut.placeOrder()

        XCTAssertEqual(mockOrderRepo.placeOrderCallCount, 1)
        XCTAssertTrue(sut.showSuccessAlert)
        XCTAssertNotNil(sut.placedOrder)
        XCTAssertEqual(mockCartRepo.clearCallCount, 1)
        XCTAssertFalse(sut.isProcessing)
    }

    func testPlaceOrder_failure_setsErrorMessage() async {
        sut.street = "123 Main St"
        sut.city = "New York"
        sut.zipCode = "10001"
        sut.phone = "555-1234"
        mockOrderRepo.shouldFailPlaceOrder = true

        await sut.placeOrder()

        XCTAssertEqual(sut.errorMessage, "Failed to place order. Please try again.")
        XCTAssertFalse(sut.showSuccessAlert)
        XCTAssertNil(sut.placedOrder)
        XCTAssertEqual(mockCartRepo.clearCallCount, 0)
    }
}
