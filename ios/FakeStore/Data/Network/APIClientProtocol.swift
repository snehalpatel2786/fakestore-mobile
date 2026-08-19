import Foundation

protocol APIClientProtocol: Sendable {
    func fetch<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T
}

extension APIClient: APIClientProtocol {}
