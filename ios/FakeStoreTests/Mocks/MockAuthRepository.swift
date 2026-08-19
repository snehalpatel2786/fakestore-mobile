import Foundation
@testable import FakeStore

final class MockAuthRepository: AuthRepositoryProtocol {
    var currentUser: User?
    var isLoading = false
    var errorMessage: String?
    var isLoggedIn: Bool { currentUser != nil }

    var stubbedLoginResult = true
    var stubbedRegisterResult = true
    var loginCallCount = 0
    var registerCallCount = 0
    var logoutCallCount = 0
    var restoreSessionCallCount = 0

    var lastLoginUsername: String?
    var lastLoginPassword: String?

    func login(username: String, password: String) async -> Bool {
        loginCallCount += 1
        lastLoginUsername = username
        lastLoginPassword = password
        if stubbedLoginResult {
            currentUser = ProductFixtures.sampleUser
        }
        return stubbedLoginResult
    }

    func register(firstName: String, lastName: String, email: String, username: String, password: String, phone: String) async -> Bool {
        registerCallCount += 1
        return stubbedRegisterResult
    }

    func logout() {
        logoutCallCount += 1
        currentUser = nil
    }

    func restoreSession() async {
        restoreSessionCallCount += 1
    }
}
