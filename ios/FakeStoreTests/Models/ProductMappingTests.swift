import XCTest
@testable import FakeStore

final class ProductMappingTests: XCTestCase {

    func testProductFromDTO_mapsAllFields() {
        let dto = ProductFixtures.sampleProductDTO
        let product = Product(from: dto)

        XCTAssertEqual(product.id, dto.id)
        XCTAssertEqual(product.title, dto.title)
        XCTAssertEqual(product.price, dto.price)
        XCTAssertEqual(product.description, dto.description)
        XCTAssertEqual(product.category, dto.category)
        XCTAssertEqual(product.imageUrl, dto.image)
        XCTAssertEqual(product.ratingValue, dto.rating.rate)
        XCTAssertEqual(product.ratingCount, dto.rating.count)
    }

    func testProductFromDTO_imageUrlMappedFromImageField() {
        let dto = ProductDTO(
            id: 99,
            title: "Test",
            price: 1.0,
            description: "desc",
            category: "cat",
            image: "https://example.com/custom-image.png",
            rating: RatingDTO(rate: 0.0, count: 0)
        )
        let product = Product(from: dto)
        XCTAssertEqual(product.imageUrl, "https://example.com/custom-image.png")
    }

    func testUserFromDTO_mapsAllFields() {
        let dto = ProductFixtures.sampleUserDTO
        let user = User(from: dto)

        XCTAssertEqual(user.id, dto.id)
        XCTAssertEqual(user.email, dto.email)
        XCTAssertEqual(user.username, dto.username)
        XCTAssertEqual(user.firstName, dto.name.firstname)
        XCTAssertEqual(user.lastName, dto.name.lastname)
        XCTAssertEqual(user.phone, dto.phone)
        XCTAssertEqual(user.city, dto.address?.city)
        XCTAssertEqual(user.street, dto.address?.street)
    }

    func testUserFromDTO_nilIdDefaultsToZero() {
        let dto = UserDTO(
            id: nil,
            email: "test@test.com",
            username: "testuser",
            password: "pass",
            name: NameDTO(firstname: "Test", lastname: "User"),
            address: nil,
            phone: "555-0000"
        )
        let user = User(from: dto)
        XCTAssertEqual(user.id, 0)
        XCTAssertNil(user.city)
        XCTAssertNil(user.street)
    }

    func testUserFullName() {
        let user = ProductFixtures.sampleUser
        XCTAssertEqual(user.fullName, "John Doe")
    }

    func testCartItemSubtotal() {
        let item = ProductFixtures.makeCartItem(
            product: ProductFixtures.sampleProduct,
            quantity: 3
        )
        XCTAssertEqual(item.subtotal, 29.99 * 3, accuracy: 0.001)
    }

    func testCartItemId_equalsProductId() {
        let item = ProductFixtures.makeCartItem()
        XCTAssertEqual(item.id, item.product.id)
    }

    func testOrderInitFromRecord_decodesItemsCorrectly() {
        let items = [ProductFixtures.makeCartItem(quantity: 2)]
        let encoder = JSONEncoder()
        let itemsData = try! encoder.encode(items)

        let record = OrderRecord(
            id: "order-123",
            itemsData: itemsData,
            totalAmount: 59.98,
            status: "shipped",
            shippingAddress: "123 Main St"
        )

        let order = Order(from: record)
        XCTAssertNotNil(order)
        XCTAssertEqual(order?.id, "order-123")
        XCTAssertEqual(order?.items.count, 1)
        XCTAssertEqual(order?.items.first?.quantity, 2)
        XCTAssertEqual(order?.totalAmount, 59.98)
        XCTAssertEqual(order?.status, .shipped)
        XCTAssertEqual(order?.shippingAddress, "123 Main St")
    }

    func testOrderInitFromRecord_invalidDataReturnsNil() {
        let record = OrderRecord(
            itemsData: Data("invalid json".utf8),
            totalAmount: 0,
            shippingAddress: ""
        )
        let order = Order(from: record)
        XCTAssertNil(order)
    }

    func testOrderItemCount() {
        let items = [
            ProductFixtures.makeCartItem(quantity: 2),
            ProductFixtures.makeCartItem(product: ProductFixtures.secondProduct, quantity: 3)
        ]
        let order = Order(items: items, totalAmount: 100.0, shippingAddress: "test")
        XCTAssertEqual(order.itemCount, 5)
    }

    func testOrderStatusDisplayName() {
        XCTAssertEqual(OrderStatus.placed.displayName, "Placed")
        XCTAssertEqual(OrderStatus.shipped.displayName, "Shipped")
        XCTAssertEqual(OrderStatus.delivered.displayName, "Delivered")
    }
}
