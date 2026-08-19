import XCTest
@testable import FakeStore

final class CartViewModelTests: XCTestCase {
    var sut: CartViewModel!
    var mockCartRepo: MockCartRepository!

    override func setUp() {
        super.setUp()
        mockCartRepo = MockCartRepository()
        sut = CartViewModel(cartRepository: mockCartRepo)
    }

    override func tearDown() {
        sut = nil
        mockCartRepo = nil
        super.tearDown()
    }

    // MARK: - Computed Properties

    func testItems_delegatesToRepository() {
        mockCartRepo.addItem(ProductFixtures.sampleProduct)

        XCTAssertEqual(sut.items.count, 1)
        XCTAssertEqual(sut.items.first?.product.id, ProductFixtures.sampleProduct.id)
    }

    func testTotalAmount_delegatesToRepository() {
        mockCartRepo.addItem(ProductFixtures.sampleProduct, quantity: 2)

        XCTAssertEqual(sut.totalAmount, 29.99 * 2, accuracy: 0.001)
    }

    func testIsEmpty_delegatesToRepository() {
        XCTAssertTrue(sut.isEmpty)

        mockCartRepo.addItem(ProductFixtures.sampleProduct)
        XCTAssertFalse(sut.isEmpty)
    }

    func testItemCount_delegatesToRepository() {
        mockCartRepo.addItem(ProductFixtures.sampleProduct, quantity: 3)
        mockCartRepo.addItem(ProductFixtures.secondProduct, quantity: 2)

        XCTAssertEqual(sut.itemCount, 5)
    }

    // MARK: - Actions

    func testUpdateQuantity_delegatesToRepository() {
        mockCartRepo.addItem(ProductFixtures.sampleProduct)
        sut.updateQuantity(productId: ProductFixtures.sampleProduct.id, quantity: 5)

        XCTAssertEqual(mockCartRepo.updateQuantityCallCount, 1)
        XCTAssertEqual(mockCartRepo.items.first?.quantity, 5)
    }

    func testRemoveItem_delegatesToRepository() {
        mockCartRepo.addItem(ProductFixtures.sampleProduct)
        sut.removeItem(productId: ProductFixtures.sampleProduct.id)

        XCTAssertEqual(mockCartRepo.removeItemCallCount, 1)
        XCTAssertTrue(mockCartRepo.items.isEmpty)
    }

    func testRemoveItems_atOffsets() {
        mockCartRepo.addItem(ProductFixtures.sampleProduct)
        mockCartRepo.addItem(ProductFixtures.secondProduct)

        sut.removeItems(at: IndexSet(integer: 0))

        XCTAssertEqual(mockCartRepo.items.count, 1)
        XCTAssertEqual(mockCartRepo.items.first?.product.id, ProductFixtures.secondProduct.id)
    }
}
