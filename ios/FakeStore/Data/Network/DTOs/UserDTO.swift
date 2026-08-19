import Foundation

struct UserDTO: Codable {
    let id: Int?
    let email: String
    let username: String
    let password: String
    let name: NameDTO
    let address: AddressDTO?
    let phone: String
}

struct NameDTO: Codable {
    let firstname: String
    let lastname: String
}

struct AddressDTO: Codable {
    let city: String?
    let street: String?
    let number: Int?
    let zipcode: String?
    let geolocation: GeolocationDTO?
}

struct GeolocationDTO: Codable {
    let lat: String?
    let long: String?
}
