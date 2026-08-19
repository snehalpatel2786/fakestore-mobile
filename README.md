# FakeStore — Enterprise Mobile App

A dual-platform e-commerce app (Android + iOS) with a complete enterprise development lifecycle: testing, quality gates, CI/CD, and build automation.

## Architecture

Both platforms implement MVVM + Repository pattern against the [Fake Store API](https://fakestoreapi.com).

| | Android | iOS |
|---|---------|-----|
| **Language** | Kotlin | Swift |
| **UI** | Jetpack Compose | SwiftUI |
| **DI** | Hilt | Manual init injection |
| **Network** | Retrofit + OkHttp | URLSession (actor) |
| **Database** | Room | SwiftData |
| **State** | StateFlow | @Observable |
| **Tests** | JUnit5 + MockK + Turbine | XCTest + protocol mocks |

## Quick Start

### Prerequisites
- macOS 14+
- Xcode 15+ (with Command Line Tools)
- Homebrew

### Setup

```bash
# Full automated setup (installs Java 17, Gradle, Android SDK, linters, etc.)
bash scripts/setup.sh

# Install git hooks
make setup-hooks
```

### Common Commands

```bash
make help              # Show all available commands
make lint              # Run all linters (Detekt, SwiftLint)
make format            # Auto-format all code
make test              # Run all unit tests
make coverage          # Run tests with coverage reports
make build             # Build both platforms
make quality-check     # Full quality pipeline (lint + test + coverage)
make ci-all            # Simulate full CI locally
```

## Project Structure

```
.
├── android/                    # Android app (Kotlin/Compose)
│   ├── app/src/main/          # Production code
│   ├── app/src/test/          # Unit tests
│   ├── app/src/androidTest/   # UI tests
│   └── config/detekt/         # Static analysis config
├── ios/                        # iOS app (SwiftUI)
│   ├── FakeStore/             # Production code
│   ├── FakeStoreTests/        # Unit tests
│   ├── FakeStoreUITests/      # UI tests
│   ├── fastlane/              # Build automation
│   └── scripts/               # Coverage scripts
├── .github/
│   ├── workflows/             # CI/CD (GitHub Actions)
│   ├── dependabot.yml         # Dependency scanning
│   └── PULL_REQUEST_TEMPLATE.md
├── scripts/                    # Setup and utility scripts
├── docs/                       # Architecture and testing guides
├── Makefile                    # Task runner
├── quality-gates.yml           # Quality thresholds
└── CONTRIBUTING.md             # Development workflow
```

## Quality Gates

| Gate | Threshold |
|------|-----------|
| Code coverage (overall) | >= 40% (ramping to 80%) |
| Coverage on changed files | >= 60% |
| Lint errors | 0 |
| Tests | All must pass |
| Build | Must succeed |

## CI/CD

Every PR triggers: lint → test → coverage → build (both platforms).
See [.github/workflows/](.github/workflows/) for details.

## Documentation

- [Architecture](docs/architecture.md) — MVVM + Repository pattern details
- [Testing Guide](docs/testing-guide.md) — How to write tests for each layer
- [Contributing](CONTRIBUTING.md) — Branch strategy, PR process, commit format
