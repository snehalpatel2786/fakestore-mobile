import Foundation
@testable import FakeStore

enum ProductFixtures {
    static let sampleProduct = Product(
        id: 1,
        title: "Test Product",
        price: 29.99,
        description: "A sample product for testing",
        category: "electronics",
        imageUrl: "https://fakestoreapi.com/img/1.jpg",
        ratingValue: 4.5,
        ratingCount: 120
    )

    static let secondProduct = Product(
        id: 2,
        title: "Another Product",
        price: 49.99,
        description: "Another sample for testing",
        category: "jewelery",
        imageUrl: "https://fakestoreapi.com/img/2.jpg",
        ratingValue: 3.8,
        ratingCount: 85
    )

    static let thirdProduct = Product(
        id: 3,
        title: "Clothing Item",
        price: 19.99,
        description: "A men's clothing product",
        category: "men's clothing",
        imageUrl: "https://fakestoreapi.com/img/3.jpg",
        ratingValue: 4.1,
        ratingCount: 200
    )

    static let allProducts = [sampleProduct, secondProduct, thirdProduct]

    static let allCategories = ["electronics", "jewelery", "men's clothing", "women's clothing"]

    static func makeCartItem(product: Product = sampleProduct, quantity: Int = 1) -> CartItem {
        CartItem(product: product, quantity: quantity)
    }

    static let sampleUser = User(
        id: 1,
        email: "john@example.com",
        username: "johnd",
        firstName: "John",
        lastName: "Doe",
        phone: "1-570-236-7033",
        city: "kilcoole",
        street: "new road"
    )

    static let sampleProductDTO = ProductDTO(
        id: 1,
        title: "Fjallraven Backpack",
        price: 109.95,
        description: "Your perfect pack for everyday use",
        category: "men's clothing",
        image: "https://fakestoreapi.com/img/81fPKd-2AYL._AC_SL1500_.jpg",
        rating: RatingDTO(rate: 3.9, count: 120)
    )

    static let sampleUserDTO = UserDTO(
        id: 1,
        email: "john@gmail.com",
        username: "johnd",
        password: "m38rmF$",
        name: NameDTO(firstname: "John", lastname: "Doe"),
        address: AddressDTO(
            city: "kilcoole",
            street: "new road",
            number: 7682,
            zipcode: "12926-3874",
            geolocation: GeolocationDTO(lat: "-37.3159", long: "81.1496")
        ),
        phone: "1-570-236-7033"
    )

    static func makeSampleOrder(items: [CartItem]? = nil) -> Order {
        let cartItems = items ?? [makeCartItem(), makeCartItem(product: secondProduct, quantity: 2)]
        let total = cartItems.reduce(0.0) { $0 + $1.product.price * Double($1.quantity) }
        return Order(
            id: "test-order-1",
            items: cartItems,
            totalAmount: total,
            status: .placed,
            shippingAddress: "123 Test St, Test City, 12345"
        )
    }
}
