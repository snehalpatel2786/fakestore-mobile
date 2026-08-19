# Contributing to FakeStore

## Quick Start

```bash
# 1. Clone and setup
git clone <repo-url>
cd "Mobile App"
bash scripts/setup.sh

# 2. Install pre-commit hooks
make setup-hooks

# 3. Verify everything works
make quality-check
```

## Branching Strategy

We use trunk-based development with short-lived feature branches.

```
main (protected)
 ├── feature/TICKET-123-add-search-filters
 ├── fix/TICKET-456-cart-total-rounding
 └── test/TICKET-789-checkout-coverage
```

**Branch naming:** `type/TICKET-ID-short-description`
- `feature/` — new functionality
- `fix/` — bug fixes
- `refactor/` — code restructuring
- `test/` — test additions/improvements
- `ci/` — CI/CD changes

## Commit Messages

We use [Conventional Commits](https://www.conventionalcommits.org/). Pre-commit hooks enforce this.

```
type(scope): description

Types:  feat, fix, refactor, test, ci, docs, style, perf, build, chore
Scopes: android, ios, shared, ci (optional)
```

**Examples:**
```
feat(android): add product search with category filtering
fix(ios): resolve cart total calculation with decimal precision
test: add HomeViewModel unit tests for both platforms
ci: add coverage reporting to PR checks
refactor(android): extract repository interfaces for testability
```

## Pull Request Process

1. Create a branch from `main`
2. Make changes, following code conventions
3. Run `make quality-check` locally — this runs lint + test + coverage
4. Push and create a PR using the PR template
5. Wait for CI checks to pass (lint, test, coverage, build)
6. Get at least 1 code review approval
7. Squash-merge into `main`

## Code Conventions

### Android (Kotlin)
- Follow [Kotlin coding conventions](https://kotlinlang.org/docs/coding-conventions.html)
- Compose functions: PascalCase
- ViewModels: expose `StateFlow`, never `MutableStateFlow`
- Repositories: always behind interfaces (`IXxxRepository`)
- DI: constructor injection via Hilt `@Inject`
- Tests: JUnit5 + MockK + Turbine

### iOS (Swift)
- Follow [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/)
- Views: SwiftUI with `@Observable` ViewModels
- Repositories: always behind protocols (`XxxRepositoryProtocol`)
- Async: use `async/await`, not Combine
- Tests: XCTest with protocol-based mocks

### Both Platforms
- Max line length: 120 characters
- All interactive UI elements must have `testTag` (Android) / `accessibilityIdentifier` (iOS)
- Test tag naming: `screen_element_variant` (e.g., `home_product_card_1`)

## Quality Gates

All PRs must pass:
- Zero lint errors (Detekt, SwiftLint)
- All tests pass
- Coverage >= 40% overall (ramping to 80%)
- Coverage >= 60% on changed files
- Build succeeds on both platforms

## Available Make Commands

Run `make help` to see all available commands. Key ones:

| Command | Description |
|---------|-------------|
| `make lint` | Run all linters |
| `make format` | Auto-format all code |
| `make test` | Run all unit tests |
| `make coverage` | Generate coverage reports |
| `make build` | Build both platforms |
| `make quality-check` | Full quality pipeline |
| `make ci-all` | Simulate full CI locally |
