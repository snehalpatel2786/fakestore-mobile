import XCTest
@testable import FakeStore

final class CartRepositoryTests: XCTestCase {
    var sut: CartRepository!

    override func setUp() {
        super.setUp()
        sut = CartRepository()
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    // MARK: - Add Item

    func testAddItem_addsNewProduct() {
        sut.addItem(ProductFixtures.sampleProduct)

        XCTAssertEqual(sut.items.count, 1)
        XCTAssertEqual(sut.items.first?.product.id, ProductFixtures.sampleProduct.id)
        XCTAssertEqual(sut.items.first?.quantity, 1)
    }

    func testAddItem_incrementsQuantityForExistingProduct() {
        sut.addItem(ProductFixtures.sampleProduct)
        sut.addItem(ProductFixtures.sampleProduct)

        XCTAssertEqual(sut.items.count, 1)
        XCTAssertEqual(sut.items.first?.quantity, 2)
    }

    func testAddItem_withCustomQuantity() {
        sut.addItem(ProductFixtures.sampleProduct, quantity: 5)

        XCTAssertEqual(sut.items.first?.quantity, 5)
    }

    func testAddItem_multipleProducts() {
        sut.addItem(ProductFixtures.sampleProduct)
        sut.addItem(ProductFixtures.secondProduct)

        XCTAssertEqual(sut.items.count, 2)
    }

    // MARK: - Remove Item

    func testRemoveItem_removesProduct() {
        sut.addItem(ProductFixtures.sampleProduct)
        sut.removeItem(productId: ProductFixtures.sampleProduct.id)

        XCTAssertTrue(sut.items.isEmpty)
    }

    func testRemoveItem_nonexistentId_doesNothing() {
        sut.addItem(ProductFixtures.sampleProduct)
        sut.removeItem(productId: 999)

        XCTAssertEqual(sut.items.count, 1)
    }

    // MARK: - Update Quantity

    func testUpdateQuantity_changesQuantity() {
        sut.addItem(ProductFixtures.sampleProduct)
        sut.updateQuantity(productId: ProductFixtures.sampleProduct.id, quantity: 10)

        XCTAssertEqual(sut.items.first?.quantity, 10)
    }

    func testUpdateQuantity_zeroRemovesItem() {
        sut.addItem(ProductFixtures.sampleProduct)
        sut.updateQuantity(productId: ProductFixtures.sampleProduct.id, quantity: 0)

        XCTAssertTrue(sut.items.isEmpty)
    }

    func testUpdateQuantity_negativeRemovesItem() {
        sut.addItem(ProductFixtures.sampleProduct)
        sut.updateQuantity(productId: ProductFixtures.sampleProduct.id, quantity: -1)

        XCTAssertTrue(sut.items.isEmpty)
    }

    // MARK: - Computed Properties

    func testTotalAmount_calculatesCorrectly() {
        sut.addItem(ProductFixtures.sampleProduct, quantity: 2) // 29.99 * 2
        sut.addItem(ProductFixtures.secondProduct, quantity: 1) // 49.99 * 1

        XCTAssertEqual(sut.totalAmount, 29.99 * 2 + 49.99, accuracy: 0.001)
    }

    func testTotalAmount_emptyCartIsZero() {
        XCTAssertEqual(sut.totalAmount, 0.0)
    }

    func testItemCount_sumsQuantities() {
        sut.addItem(ProductFixtures.sampleProduct, quantity: 3)
        sut.addItem(ProductFixtures.secondProduct, quantity: 2)

        XCTAssertEqual(sut.itemCount, 5)
    }

    func testIsEmpty_trueWhenNoItems() {
        XCTAssertTrue(sut.isEmpty)
    }

    func testIsEmpty_falseWhenHasItems() {
        sut.addItem(ProductFixtures.sampleProduct)
        XCTAssertFalse(sut.isEmpty)
    }

    // MARK: - Query

    func testQuantityForProduct_returnsCorrectQuantity() {
        sut.addItem(ProductFixtures.sampleProduct, quantity: 3)

        XCTAssertEqual(sut.quantityForProduct(ProductFixtures.sampleProduct.id), 3)
    }

    func testQuantityForProduct_unknownProduct_returnsZero() {
        XCTAssertEqual(sut.quantityForProduct(999), 0)
    }

    func testIsInCart_returnsTrueForAddedProduct() {
        sut.addItem(ProductFixtures.sampleProduct)

        XCTAssertTrue(sut.isInCart(ProductFixtures.sampleProduct.id))
    }

    func testIsInCart_returnsFalseForMissingProduct() {
        XCTAssertFalse(sut.isInCart(999))
    }

    // MARK: - Clear

    func testClear_removesAllItems() {
        sut.addItem(ProductFixtures.sampleProduct)
        sut.addItem(ProductFixtures.secondProduct)
        sut.clear()

        XCTAssertTrue(sut.items.isEmpty)
        XCTAssertEqual(sut.totalAmount, 0.0)
    }
}
