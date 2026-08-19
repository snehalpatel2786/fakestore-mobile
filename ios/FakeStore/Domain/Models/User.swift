import Foundation

struct User: Identifiable, Codable {
    let id: Int
    let email: String
    let username: String
    let firstName: String
    let lastName: String
    let phone: String
    let city: String?
    let street: String?

    var fullName: String {
        "\(firstName) \(lastName)"
    }

    init(id: Int, email: String, username: String, firstName: String, lastName: String, phone: String, city: String? = nil, street: String? = nil) {
        self.id = id
        self.email = email
        self.username = username
        self.firstName = firstName
        self.lastName = lastName
        self.phone = phone
        self.city = city
        self.street = street
    }

    init(from dto: UserDTO) {
        self.id = dto.id ?? 0
        self.email = dto.email
        self.username = dto.username
        self.firstName = dto.name.firstname
        self.lastName = dto.name.lastname
        self.phone = dto.phone
        self.city = dto.address?.city
        self.street = dto.address?.street
    }
}
