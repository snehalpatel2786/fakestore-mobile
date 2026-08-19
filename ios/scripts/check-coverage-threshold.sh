#!/bin/bash
set -euo pipefail

THRESHOLD=${1:-40}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IOS_DIR="$(dirname "$SCRIPT_DIR")"
cd "$IOS_DIR"

# Check if coverage.json exists, if not generate it
if [ ! -f "coverage.json" ]; then
    echo "No coverage.json found. Running coverage report first..."
    bash scripts/coverage-report.sh
fi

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

echo "Coverage: ${COVERAGE}%"
echo "Threshold: ${THRESHOLD}%"

PASS=$(python3 -c "print('yes' if float('${COVERAGE}') >= float('${THRESHOLD}') else 'no')")

if [ "$PASS" = "yes" ]; then
    echo "✓ Coverage meets threshold"
    exit 0
else
    echo "✗ Coverage below threshold (${COVERAGE}% < ${THRESHOLD}%)"
    exit 1
fi
