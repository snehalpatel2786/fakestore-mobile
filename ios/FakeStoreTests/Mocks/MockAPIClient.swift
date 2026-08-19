import Foundation
@testable import FakeStore

final class MockAPIClient: APIClientProtocol, @unchecked Sendable {
    var stubbedResult: Any?
    var stubbedError: Error?
    var fetchCallCount = 0
    var lastEndpoint: APIEndpoint?

    func fetch<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        fetchCallCount += 1
        lastEndpoint = endpoint
        if let error = stubbedError {
            throw error
        }
        guard let result = stubbedResult as? T else {
            throw APIError.decodingError
        }
        return result
    }
}
