import Foundation

protocol AuthRepositoryProtocol: AnyObject {
    var currentUser: User? { get }
    var isLoading: Bool { get }
    var errorMessage: String? { get }
    var isLoggedIn: Bool { get }

    func login(username: String, password: String) async -> Bool
    func register(firstName: String, lastName: String, email: String, username: String, password: String, phone: String) async -> Bool
    func logout()
    func restoreSession() async
}

extension AuthRepository: AuthRepositoryProtocol {}
