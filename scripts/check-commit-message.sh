#!/bin/bash
# Validates conventional commit message format
# Format: type(scope): description
# Types: feat, fix, refactor, test, ci, docs, style, perf, build, chore
# Scopes: android, ios, shared, ci (optional)

COMMIT_MSG_FILE="${1:-.git/COMMIT_EDITMSG}"

if [ ! -f "$COMMIT_MSG_FILE" ]; then
    echo "Error: Commit message file not found: $COMMIT_MSG_FILE"
    exit 1
fi

COMMIT_MSG=$(head -1 "$COMMIT_MSG_FILE")

# Allow merge commits
if echo "$COMMIT_MSG" | grep -qE "^Merge "; then
    exit 0
fi

# Allow revert commits
if echo "$COMMIT_MSG" | grep -qE "^Revert "; then
    exit 0
fi

# Validate conventional commit format
PATTERN="^(feat|fix|refactor|test|ci|docs|style|perf|build|chore)(\((android|ios|shared|ci)\))?: .{1,72}$"

if ! echo "$COMMIT_MSG" | grep -qE "$PATTERN"; then
    echo ""
    echo "ERROR: Invalid commit message format."
    echo ""
    echo "Expected: type(scope): description"
    echo ""
    echo "Types:  feat, fix, refactor, test, ci, docs, style, perf, build, chore"
    echo "Scopes: android, ios, shared, ci (optional)"
    echo ""
    echo "Examples:"
    echo "  feat(android): add product search filtering"
    echo "  fix(ios): resolve cart total calculation bug"
    echo "  test: add HomeViewModel unit tests"
    echo "  ci: add PR coverage reporting"
    echo ""
    echo "Your message: $COMMIT_MSG"
    echo ""
    exit 1
fi
