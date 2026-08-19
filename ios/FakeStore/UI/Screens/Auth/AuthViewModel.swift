import Foundation

@Observable
class AuthViewModel {
    var loginUsername = ""
    var loginPassword = ""
    var registerFirstName = ""
    var registerLastName = ""
    var registerEmail = ""
    var registerUsername = ""
    var registerPassword = ""
    var registerPhone = ""

    private let authRepository: any AuthRepositoryProtocol

    init(authRepository: any AuthRepositoryProtocol) {
        self.authRepository = authRepository
    }

    var isLoading: Bool {
        authRepository.isLoading
    }

    var errorMessage: String? {
        authRepository.errorMessage
    }

    var isLoggedIn: Bool {
        authRepository.isLoggedIn
    }

    var isLoginFormValid: Bool {
        !loginUsername.trimmingCharacters(in: .whitespaces).isEmpty &&
        !loginPassword.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var isRegisterFormValid: Bool {
        !registerFirstName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !registerLastName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !registerEmail.trimmingCharacters(in: .whitespaces).isEmpty &&
        !registerUsername.trimmingCharacters(in: .whitespaces).isEmpty &&
        !registerPassword.trimmingCharacters(in: .whitespaces).isEmpty &&
        !registerPhone.trimmingCharacters(in: .whitespaces).isEmpty
    }

    func login() async -> Bool {
        await authRepository.login(username: loginUsername, password: loginPassword)
    }

    func register() async -> Bool {
        await authRepository.register(
            firstName: registerFirstName,
            lastName: registerLastName,
            email: registerEmail,
            username: registerUsername,
            password: registerPassword,
            phone: registerPhone
        )
    }

    func fillDemoCredentials() {
        loginUsername = Constants.DemoCredentials.username
        loginPassword = Constants.DemoCredentials.password
    }
}
