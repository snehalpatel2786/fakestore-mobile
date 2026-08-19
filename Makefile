.PHONY: help setup lint format test coverage build quality-check clean
.DEFAULT_GOAL := help

# =============================================
# Help
# =============================================
help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-25s\033[0m %s\n", $$1, $$2}'

# =============================================
# Setup
# =============================================
setup: ## Run full environment setup
	@echo "Running setup script..."
	@bash scripts/setup.sh

setup-hooks: ## Install pre-commit hooks
	@pre-commit install
	@pre-commit install --hook-type commit-msg
	@echo "✓ Pre-commit hooks installed"

# =============================================
# Lint
# =============================================
lint: lint-android lint-ios ## Run all linters

lint-android: ## Run Android linters (Detekt + ktlint + Android Lint)
	@echo "--- Android Lint ---"
	cd android && ./gradlew detekt spotlessCheck lint --quiet

lint-ios: ## Run iOS linter (SwiftLint)
	@echo "--- iOS Lint ---"
	swiftlint lint --strict --config ios/.swiftlint.yml ios/FakeStore/

# =============================================
# Format
# =============================================
format: format-android format-ios ## Auto-format all code

format-android: ## Auto-format Android code
	@echo "--- Formatting Android ---"
	cd android && ./gradlew spotlessApply

format-ios: ## Auto-format iOS code
	@echo "--- Formatting iOS ---"
	swiftformat ios/FakeStore/ ios/FakeStoreTests/ ios/FakeStoreUITests/

format-check: format-check-android format-check-ios ## Check formatting without applying

format-check-android: ## Check Android formatting
	cd android && ./gradlew spotlessCheck

format-check-ios: ## Check iOS formatting
	swiftformat --lint ios/FakeStore/ ios/FakeStoreTests/ ios/FakeStoreUITests/

# =============================================
# Test
# =============================================
test: test-android test-ios ## Run all unit tests

test-android: ## Run Android unit tests
	@echo "--- Android Unit Tests ---"
	cd android && ./gradlew testDebugUnitTest

test-ios: ## Run iOS unit tests
	@echo "--- iOS Unit Tests ---"
	cd ios && xcodebuild test \
		-scheme FakeStore \
		-destination 'platform=iOS Simulator,name=iPhone 16' \
		-quiet

test-ui-android: ## Run Android instrumented tests (requires emulator)
	@echo "--- Android UI Tests ---"
	cd android && ./gradlew connectedDebugAndroidTest

test-ui-ios: ## Run iOS UI tests (requires simulator)
	@echo "--- iOS UI Tests ---"
	cd ios && xcodebuild test \
		-scheme FakeStoreUITests \
		-destination 'platform=iOS Simulator,name=iPhone 16' \
		-quiet

# =============================================
# Coverage
# =============================================
coverage: coverage-android coverage-ios ## Generate coverage reports for both platforms

coverage-android: ## Generate Android coverage report (JaCoCo)
	@echo "--- Android Coverage ---"
	cd android && ./gradlew testDebugUnitTest jacocoTestReport
	@echo "Report: android/app/build/reports/jacoco/jacocoTestReport/html/index.html"

coverage-ios: ## Generate iOS coverage report
	@echo "--- iOS Coverage ---"
	cd ios && xcodebuild test \
		-scheme FakeStore \
		-destination 'platform=iOS Simulator,name=iPhone 16' \
		-enableCodeCoverage YES \
		-resultBundlePath TestResults.xcresult \
		-quiet
	cd ios && xcrun xccov view --report TestResults.xcresult

coverage-check-android: coverage-android ## Check Android coverage meets threshold
	cd android && ./gradlew jacocoTestCoverageVerification

coverage-check-ios: ## Check iOS coverage meets threshold
	cd ios && bash scripts/check-coverage-threshold.sh 40

# =============================================
# Build
# =============================================
build: build-android build-ios ## Build both platforms

build-android: ## Build Android debug APK
	@echo "--- Android Build ---"
	cd android && ./gradlew assembleDebug
	@echo "APK: android/app/build/outputs/apk/debug/"

build-android-staging: ## Build Android staging APK
	cd android && ./gradlew assembleStaging

build-android-release: ## Build Android release APK (requires signing config)
	cd android && ./gradlew assembleRelease

build-ios: ## Build iOS app for simulator
	@echo "--- iOS Build ---"
	cd ios && xcodebuild build \
		-scheme FakeStore \
		-destination 'generic/platform=iOS Simulator' \
		-quiet

# =============================================
# Quality Gates
# =============================================
quality-check: ## Run full quality pipeline (lint + test + coverage)
	@echo "============================================="
	@echo "  Running Full Quality Pipeline"
	@echo "============================================="
	@echo ""
	$(MAKE) lint
	@echo ""
	$(MAKE) test
	@echo ""
	$(MAKE) coverage
	@echo ""
	@echo "============================================="
	@echo "  ✓ All Quality Gates Passed"
	@echo "============================================="

# =============================================
# CI Simulation (run what CI runs, locally)
# =============================================
ci-android: lint-android test-android coverage-android build-android ## Run full Android CI pipeline locally

ci-ios: lint-ios test-ios coverage-ios build-ios ## Run full iOS CI pipeline locally

ci-all: ci-android ci-ios ## Run full CI pipeline for both platforms

# =============================================
# Clean
# =============================================
clean: ## Clean all build artifacts
	@echo "--- Cleaning ---"
	cd android && ./gradlew clean
	cd ios && xcodebuild clean -scheme FakeStore -quiet
	rm -rf ios/TestResults.xcresult ios/coverage.json
	@echo "✓ Clean complete"
