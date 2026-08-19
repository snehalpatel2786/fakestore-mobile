# Testing Guide

## Testing Strategy

```
                    ┌──────────────┐
                   │   UI Tests    │  Few, slow, high confidence
                  │  (Compose/    │  End-to-end user flows
                 │   XCUITest)   │
                ├──────────────────┤
               │  Integration Tests │  Repository + real DB
              │  (Room in-memory,  │  API mocking
             │   test containers)  │
            ├────────────────────────┤
           │      Unit Tests         │  Many, fast, isolated
          │  ViewModels, Repos,     │  Mock all dependencies
         │  Mappers, Validators    │
        └────────────────────────────┘
```

## Running Tests

```bash
make test              # All unit tests (both platforms)
make test-android      # Android unit tests only
make test-ios          # iOS unit tests only
make test-ui-android   # Android instrumented tests (needs emulator)
make test-ui-ios       # iOS UI tests (needs simulator)
make coverage          # Tests + coverage reports
```

## Android Unit Tests

### Tools
- **JUnit5** — test framework
- **MockK** — mocking (supports Kotlin coroutines, suspend functions)
- **Turbine** — testing Kotlin Flows
- **kotlinx-coroutines-test** — TestDispatcher for coroutine control

### Patterns

**ViewModel test with MockK + Turbine:**
```kotlin
@Test
fun `loadProducts emits success state`() = runTest {
    val products = listOf(ProductFactory.create())
    coEvery { productRepository.getProducts() } returns products

    viewModel.products.test {
        assertThat(awaitItem()).isInstanceOf(Result.Loading::class.java)
        assertThat(awaitItem()).isEqualTo(Result.Success(products))
    }
}
```

**Repository test with mocked API:**
```kotlin
@Test
fun `getProducts caches results`() = runTest {
    coEvery { api.getProducts() } returns listOf(productDto)

    repository.getProducts()
    repository.getProducts() // second call

    coVerify(exactly = 1) { api.getProducts() }
}
```

### File locations
- Unit tests: `android/app/src/test/java/com/fakestore/app/`
- UI tests: `android/app/src/androidTest/java/com/fakestore/app/`
- Test utilities: `.../testutil/` (factories, rules)

## iOS Unit Tests

### Tools
- **XCTest** — test framework (built-in)
- **Protocol-based mocks** — hand-written mock implementations
- No external dependencies required

### Patterns

**ViewModel test with async/await:**
```swift
func testLoadDataPopulatesProducts() async {
    let mockRepo = MockProductRepository()
    mockRepo.stubbedProducts = [ProductFixtures.iPhone]
    let viewModel = HomeViewModel(productRepository: mockRepo)

    await viewModel.loadData()

    XCTAssertEqual(viewModel.products.count, 1)
    XCTAssertEqual(viewModel.products.first?.title, "iPhone")
}
```

**Repository test with mock API client:**
```swift
func testGetProductsCachesResults() async throws {
    let mockClient = MockAPIClient()
    mockClient.stubbedResponse = [ProductFixtures.dto]
    let repo = ProductRepository(apiClient: mockClient)

    _ = try await repo.getProducts()
    _ = try await repo.getProducts()

    XCTAssertEqual(mockClient.fetchCallCount, 1)
}
```

### File locations
- Unit tests: `ios/FakeStoreTests/`
- UI tests: `ios/FakeStoreUITests/`
- Mocks: `ios/FakeStoreTests/Mocks/`
- Helpers: `ios/FakeStoreTests/Helpers/`

## Writing New Tests

### Checklist
1. Test the happy path first
2. Test error/edge cases (empty list, network error, invalid input)
3. Test state transitions (loading → success, loading → error)
4. Use descriptive test names: `test<What>_<When>_<Then>`
5. One assertion per test (prefer multiple small tests over one large test)
6. Never test implementation details — test behavior

### What to Test
- **Always:** ViewModels, Repositories, domain model mappers, validators
- **Sometimes:** Complex UI logic, navigation flows (via UI tests)
- **Never:** Composable/View layout details, theme constants, DI configuration
