import Foundation

@Observable
class ProfileViewModel {
    private let authRepository: AuthRepository

    init(authRepository: AuthRepository) {
        self.authRepository = authRepository
    }

    var isLoggedIn: Bool {
        authRepository.isLoggedIn
    }

    var currentUser: User? {
        authRepository.currentUser
    }

    func logout() {
        authRepository.logout()
    }

    func restoreSession() async {
        await authRepository.restoreSession()
    }
}
