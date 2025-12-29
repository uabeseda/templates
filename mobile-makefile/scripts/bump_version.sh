#!/bin/bash

# Script to increment version in pubspec.yaml
# Usage: ./scripts/bump_version.sh [major|minor|patch]
# Default: patch

set -e

PUBSPEC_FILE="pubspec.yaml"
BUMP_TYPE="${1:-patch}"

# Check if pubspec.yaml exists
if [ ! -f "$PUBSPEC_FILE" ]; then
    echo "Error: $PUBSPEC_FILE not found!"
    exit 1
fi

# Read current version line
VERSION_LINE=$(grep "^version:" "$PUBSPEC_FILE")

# Extract version (without build number)
# Format: version: X.Y.Z+BUILD
VERSION_WITH_BUILD=$(echo "$VERSION_LINE" | sed 's/version: //')
VERSION=$(echo "$VERSION_WITH_BUILD" | cut -d'+' -f1)

# Split version into components
MAJOR=$(echo "$VERSION" | cut -d'.' -f1)
MINOR=$(echo "$VERSION" | cut -d'.' -f2)
PATCH=$(echo "$VERSION" | cut -d'.' -f3)

# Increment based on type
case "$BUMP_TYPE" in
    major)
        MAJOR=$((MAJOR + 1))
        MINOR=0
        PATCH=0
        ;;
    minor)
        MINOR=$((MINOR + 1))
        PATCH=0
        ;;
    patch)
        PATCH=$((PATCH + 1))
        ;;
    *)
        echo "Error: Invalid bump type '$BUMP_TYPE'. Use: major, minor, or patch"
        exit 1
        ;;
esac

# Create new version with build number reset to 1
NEW_VERSION="$MAJOR.$MINOR.$PATCH+1"

# Update pubspec.yaml
sed -i.bak "s/^version: .*/version: $NEW_VERSION/" "$PUBSPEC_FILE"
rm -f "$PUBSPEC_FILE.bak"

echo "✅ Version updated: $VERSION_WITH_BUILD → $NEW_VERSION ($BUMP_TYPE)"
