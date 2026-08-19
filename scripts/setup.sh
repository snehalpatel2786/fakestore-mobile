#!/bin/bash
set -euo pipefail

echo "============================================="
echo "  FakeStore Enterprise Dev Environment Setup"
echo "============================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

check_command() {
    if command -v "$1" &> /dev/null; then
        echo -e "${GREEN}✓${NC} $1 is already installed"
        return 0
    else
        echo -e "${YELLOW}→${NC} Installing $1..."
        return 1
    fi
}

# =====================
# 1. Fix Xcode
# =====================
echo "--- Step 1: Xcode Configuration ---"
if xcodebuild -version &>/dev/null; then
    echo -e "${GREEN}✓${NC} Xcode is properly configured"
else
    echo -e "${YELLOW}→${NC} Switching xcode-select to Xcode.app (needs sudo)..."
    sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
    echo -e "${GREEN}✓${NC} Xcode configured"
fi
xcodebuild -version
echo ""

# =====================
# 2. SDKMAN + Java 17
# =====================
echo "--- Step 2: SDKMAN + Java 17 ---"
if [ -d "$HOME/.sdkman" ]; then
    echo -e "${GREEN}✓${NC} SDKMAN is already installed"
    source "$HOME/.sdkman/bin/sdkman-init.sh"
else
    echo -e "${YELLOW}→${NC} Installing SDKMAN..."
    curl -s "https://get.sdkman.io" | bash
    source "$HOME/.sdkman/bin/sdkman-init.sh"
    echo -e "${GREEN}✓${NC} SDKMAN installed"
fi

if sdk list java | grep -q "installed.*17.*tem"; then
    echo -e "${GREEN}✓${NC} Java 17 (Temurin) is already installed"
else
    echo -e "${YELLOW}→${NC} Installing Java 17 (Temurin)..."
    sdk install java 17.0.13-tem || sdk install java 17.0.12-tem || sdk install java 17.0.11-tem
    echo -e "${GREEN}✓${NC} Java 17 installed"
fi
sdk use java 17.0.13-tem 2>/dev/null || sdk use java 17.0.12-tem 2>/dev/null || sdk use java 17.0.11-tem 2>/dev/null
java -version
echo ""

# =====================
# 3. Gradle
# =====================
echo "--- Step 3: Gradle ---"
if sdk list gradle | grep -q "installed.*8.7"; then
    echo -e "${GREEN}✓${NC} Gradle 8.7 is already installed"
else
    echo -e "${YELLOW}→${NC} Installing Gradle 8.7..."
    sdk install gradle 8.7
    echo -e "${GREEN}✓${NC} Gradle 8.7 installed"
fi
echo ""

# =====================
# 4. Android SDK
# =====================
echo "--- Step 4: Android SDK ---"
if ! check_command sdkmanager; then
    echo -e "${YELLOW}→${NC} Installing Android command line tools..."
    brew install --cask android-commandlinetools
fi

export ANDROID_HOME="$HOME/Library/Android/sdk"
if [ ! -d "$ANDROID_HOME" ]; then
    mkdir -p "$ANDROID_HOME"
fi

# Add to shell profile if not already there
SHELL_PROFILE="$HOME/.zshrc"
if ! grep -q "ANDROID_HOME" "$SHELL_PROFILE" 2>/dev/null; then
    echo "" >> "$SHELL_PROFILE"
    echo "# Android SDK" >> "$SHELL_PROFILE"
    echo 'export ANDROID_HOME="$HOME/Library/Android/sdk"' >> "$SHELL_PROFILE"
    echo 'export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"' >> "$SHELL_PROFILE"
    echo -e "${GREEN}✓${NC} Added ANDROID_HOME to $SHELL_PROFILE"
fi

echo -e "${YELLOW}→${NC} Installing Android SDK components (accepting licenses)..."
yes | sdkmanager --licenses 2>/dev/null || true
sdkmanager "platforms;android-34" "build-tools;34.0.0" "platform-tools"
echo -e "${GREEN}✓${NC} Android SDK configured"
echo ""

# =====================
# 5. Generate gradlew
# =====================
echo "--- Step 5: Gradle Wrapper ---"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT/android"

if [ ! -f "gradlew" ]; then
    echo -e "${YELLOW}→${NC} Generating Gradle wrapper..."
    gradle wrapper --gradle-version 8.7
    chmod +x gradlew
    echo -e "${GREEN}✓${NC} Gradle wrapper generated"
else
    echo -e "${GREEN}✓${NC} Gradle wrapper already exists"
fi
cd "$PROJECT_ROOT"
echo ""

# =====================
# 6. Homebrew Tools
# =====================
echo "--- Step 6: Homebrew Development Tools ---"

BREW_TOOLS=(swiftlint swiftformat gh pre-commit jq ktlint detekt)
for tool in "${BREW_TOOLS[@]}"; do
    check_command "$tool" || brew install "$tool"
done

# Fastlane via gem (more reliable than Homebrew)
if ! check_command fastlane; then
    echo -e "${YELLOW}→${NC} Installing Fastlane..."
    brew install fastlane
fi
echo ""

# =====================
# 7. Verify Everything
# =====================
echo "--- Verification ---"
echo ""
echo "Java:       $(java -version 2>&1 | head -1)"
echo "Gradle:     $(gradle --version 2>&1 | grep 'Gradle ' | head -1)"
echo "Xcode:      $(xcodebuild -version 2>&1 | head -1)"
echo "Swift:      $(swift --version 2>&1 | head -1)"
echo "SwiftLint:  $(swiftlint version 2>&1)"
echo "SwiftFormat:$(swiftformat --version 2>&1)"
echo "Detekt:     $(detekt --version 2>&1 || echo 'installed')"
echo "ktlint:     $(ktlint --version 2>&1)"
echo "gh:         $(gh --version 2>&1 | head -1)"
echo "Fastlane:   $(fastlane --version 2>&1 | grep 'fastlane' | head -1)"
echo "pre-commit: $(pre-commit --version 2>&1)"
echo "Docker:     $(docker --version 2>&1)"
echo "Node:       $(node --version 2>&1)"
echo ""

# =====================
# 8. Verify Builds
# =====================
echo "--- Build Verification ---"
echo ""

echo -e "${YELLOW}→${NC} Testing Android build..."
cd "$PROJECT_ROOT/android"
source "$HOME/.sdkman/bin/sdkman-init.sh"
sdk use java 17.0.13-tem 2>/dev/null || sdk use java 17.0.12-tem 2>/dev/null || sdk use java 17.0.11-tem 2>/dev/null
if ./gradlew assembleDebug --no-daemon 2>&1 | tail -3; then
    echo -e "${GREEN}✓${NC} Android build successful"
else
    echo -e "${RED}✗${NC} Android build failed — check output above"
fi
cd "$PROJECT_ROOT"

echo ""
echo -e "${YELLOW}→${NC} Testing iOS build..."
cd "$PROJECT_ROOT/ios"
if xcodebuild build -scheme FakeStore -destination 'platform=iOS Simulator,name=iPhone 16' -quiet 2>&1 | tail -3; then
    echo -e "${GREEN}✓${NC} iOS build successful"
else
    echo -e "${RED}✗${NC} iOS build failed — check output above"
fi
cd "$PROJECT_ROOT"

echo ""
echo "============================================="
echo -e "${GREEN}  Setup Complete!${NC}"
echo "============================================="
echo ""
echo "Next steps:"
echo "  1. Run 'make lint' to check code quality"
echo "  2. Run 'make test' to run all tests"
echo "  3. Run 'make quality-check' for full quality pipeline"
