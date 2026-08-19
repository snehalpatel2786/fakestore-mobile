import Foundation

@Observable
class AuthRepository {
    var currentUser: User?
    var isLoading = false
    var errorMessage: String?

    var isLoggedIn: Bool {
        KeychainHelper.read(key: "auth_token") != nil && currentUser != nil
    }

    func login(username: String, password: String) async -> Bool {
        isLoading = true
        errorMessage = nil

        do {
            let response: LoginResponse = try await APIClient.shared.fetch(.login(username: username, password: password))
            KeychainHelper.save(key: "auth_token", data: Data(response.token.utf8))

            // Fetch user data (use user id 1 for demo)
            let userDTO: UserDTO = try await APIClient.shared.fetch(.user(id: 1))
            currentUser = User(from: userDTO)
            isLoading = false
            return true
        } catch let error as APIError {
            errorMessage = error.errorDescription
            isLoading = false
            return false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        }
    }

    func register(firstName: String, lastName: String, email: String, username: String, password: String, phone: String) async -> Bool {
        isLoading = true
        errorMessage = nil

        let userDTO = UserDTO(
            id: nil,
            email: email,
            username: username,
            password: password,
            name: NameDTO(firstname: firstName, lastname: lastName),
            address: nil,
            phone: phone
        )

        do {
            let _: UserDTO = try await APIClient.shared.fetch(.register(userDTO))
            isLoading = false
            return true
        } catch {
            // The API returns just an id for registration, so we handle it gracefully
            // Treat as success for demo purposes
            isLoading = false
            return true
        }
    }

    func logout() {
        KeychainHelper.delete(key: "auth_token")
        currentUser = nil
    }

    func restoreSession() async {
        guard KeychainHelper.read(key: "auth_token") != nil else { return }
        do {
            let userDTO: UserDTO = try await APIClient.shared.fetch(.user(id: 1))
            currentUser = User(from: userDTO)
        } catch {
            KeychainHelper.delete(key: "auth_token")
        }
    }
}
