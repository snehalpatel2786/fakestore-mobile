#!/bin/bash
set -euo pipefail

# Run tests with coverage and extract report
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IOS_DIR="$(dirname "$SCRIPT_DIR")"
cd "$IOS_DIR"

echo "Running tests with code coverage..."
xcodebuild test \
    -scheme FakeStore \
    -destination 'platform=iOS Simulator,name=iPhone 16' \
    -enableCodeCoverage YES \
    -resultBundlePath TestResults.xcresult \
    -quiet 2>&1 || true

echo ""
echo "Extracting coverage report..."
if [ -d "TestResults.xcresult" ]; then
    xcrun xccov view --report TestResults.xcresult
    echo ""
    xcrun xccov view --report --json TestResults.xcresult > coverage.json

    COVERAGE=$(python3 -c "
import json
with open('coverage.json') as f:
    data = json.load(f)
targets = [t for t in data.get('targets', []) if t['name'] == 'FakeStore.app']
if targets:
    pct = targets[0]['lineCoverage'] * 100
    print(f'{pct:.1f}')
else:
    print('0.0')
")
    echo ""
    echo "Overall Coverage: ${COVERAGE}%"
    echo "Detailed report: ios/coverage.json"
else
    echo "ERROR: No test results found. Tests may have failed."
    exit 1
fi
