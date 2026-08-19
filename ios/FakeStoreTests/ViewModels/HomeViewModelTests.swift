import XCTest
@testable import FakeStore

final class HomeViewModelTests: XCTestCase {
    var sut: HomeViewModel!
    var mockProductRepo: MockProductRepository!

    override func setUp() {
        super.setUp()
        mockProductRepo = MockProductRepository()
        sut = HomeViewModel(productRepository: mockProductRepo)
    }

    override func tearDown() {
        sut = nil
        mockProductRepo = nil
        super.tearDown()
    }

    // MARK: - Initial State

    func testInitialState() {
        XCTAssertNil(sut.selectedCategory)
        XCTAssertFalse(sut.isLoading)
        XCTAssertTrue(sut.products.isEmpty)
        XCTAssertTrue(sut.categories.isEmpty)
    }

    // MARK: - Products

    func testProducts_noCategory_returnsAll() {
        mockProductRepo.products = ProductFixtures.allProducts

        XCTAssertEqual(sut.products.count, 3)
    }

    func testProducts_withCategory_returnsFiltered() {
        mockProductRepo.products = ProductFixtures.allProducts
        sut.selectCategory("electronics")

        XCTAssertEqual(sut.products.count, 1)
        XCTAssertEqual(sut.products.first?.category, "electronics")
    }

    // MARK: - Categories

    func testCategories_delegatesToRepository() {
        mockProductRepo.categories = ProductFixtures.allCategories

        XCTAssertEqual(sut.categories, ProductFixtures.allCategories)
    }

    // MARK: - Error Message

    func testErrorMessage_delegatesToRepository() {
        mockProductRepo.errorMessage = "Network error"

        XCTAssertEqual(sut.errorMessage, "Network error")
    }

    // MARK: - Load Data

    func testLoadData_callsFetchProductsAndCategories() async {
        await sut.loadData()

        XCTAssertEqual(mockProductRepo.fetchProductsCallCount, 1)
        XCTAssertEqual(mockProductRepo.fetchCategoriesCallCount, 1)
    }

    func testLoadData_setsLoadingFalseWhenDone() async {
        await sut.loadData()

        XCTAssertFalse(sut.isLoading)
    }

    // MARK: - Refresh

    func testRefresh_callsRefreshAndFetchCategories() async {
        await sut.refresh()

        XCTAssertEqual(mockProductRepo.refreshCallCount, 1)
        XCTAssertEqual(mockProductRepo.fetchCategoriesCallCount, 1)
    }

    // MARK: - Select Category

    func testSelectCategory_setsCategory() {
        sut.selectCategory("electronics")

        XCTAssertEqual(sut.selectedCategory, "electronics")
    }

    func testSelectCategory_sameCategoryDeselects() {
        sut.selectCategory("electronics")
        sut.selectCategory("electronics")

        XCTAssertNil(sut.selectedCategory)
    }

    func testSelectCategory_differentCategorySwitches() {
        sut.selectCategory("electronics")
        sut.selectCategory("jewelery")

        XCTAssertEqual(sut.selectedCategory, "jewelery")
    }

    func testSelectCategory_nil_clearsSelection() {
        sut.selectCategory("electronics")
        sut.selectCategory(nil)

        XCTAssertNil(sut.selectedCategory)
    }
}
