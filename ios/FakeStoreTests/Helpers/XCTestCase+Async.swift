import XCTest

extension XCTestCase {
    func awaitResult<T>(
        timeout: TimeInterval = 5.0,
        _ operation: @escaping () async throws -> T
    ) async throws -> T {
        try await withCheckedThrowingContinuation { continuation in
            Task {
                do {
                    let result = try await operation()
                    continuation.resume(returning: result)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    func assertEventually(
        timeout: TimeInterval = 2.0,
        interval: TimeInterval = 0.05,
        _ condition: @escaping () -> Bool,
        _ message: String = "Condition not met within timeout"
    ) async {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return }
            try? await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
        }
        XCTFail(message)
    }
}
