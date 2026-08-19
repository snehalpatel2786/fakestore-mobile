import XCTest
@testable import FakeStore

final class ProductRepositoryTests: XCTestCase {
    var sut: ProductRepository!

    override func setUp() {
        super.setUp()
        sut = ProductRepository()
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    func testInitialState_isEmpty() {
        XCTAssertTrue(sut.products.isEmpty)
        XCTAssertTrue(sut.categories.isEmpty)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.errorMessage)
    }

    func testProductById_returnsMatchingProduct() {
        sut.products = ProductFixtures.allProducts
        let found = sut.product(by: 2)

        XCTAssertNotNil(found)
        XCTAssertEqual(found?.id, 2)
        XCTAssertEqual(found?.title, "Another Product")
    }

    func testProductById_unknownId_returnsNil() {
        sut.products = ProductFixtures.allProducts
        XCTAssertNil(sut.product(by: 999))
    }

    func testProductsInCategory_filtersCorrectly() {
        sut.products = ProductFixtures.allProducts
        let electronics = sut.products(in: "electronics")

        XCTAssertEqual(electronics.count, 1)
        XCTAssertEqual(electronics.first?.category, "electronics")
    }

    func testProductsInCategory_noMatch_returnsEmpty() {
        sut.products = ProductFixtures.allProducts
        let result = sut.products(in: "nonexistent")

        XCTAssertTrue(result.isEmpty)
    }

    func testSearch_emptyQuery_returnsAll() {
        sut.products = ProductFixtures.allProducts
        let result = sut.search(query: "")

        XCTAssertEqual(result.count, ProductFixtures.allProducts.count)
    }

    func testSearch_matchesTitle() {
        sut.products = ProductFixtures.allProducts
        let result = sut.search(query: "Clothing")

        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.title, "Clothing Item")
    }

    func testSearch_matchesDescription() {
        sut.products = ProductFixtures.allProducts
        let result = sut.search(query: "sample")

        XCTAssertEqual(result.count, 2)
    }

    func testSearch_matchesCategory() {
        sut.products = ProductFixtures.allProducts
        let result = sut.search(query: "jewelery")

        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.category, "jewelery")
    }

    func testSearch_isCaseInsensitive() {
        sut.products = ProductFixtures.allProducts
        let result = sut.search(query: "TEST PRODUCT")

        XCTAssertEqual(result.count, 1)
    }
}
