#!/bin/bash

# Script to increment build number in pubspec.yaml
# Usage: ./scripts/bump_build.sh

set -e

PUBSPEC_FILE="pubspec.yaml"

# Check if pubspec.yaml exists
if [ ! -f "$PUBSPEC_FILE" ]; then
    echo "Error: $PUBSPEC_FILE not found!"
    exit 1
fi

# Read current version line
VERSION_LINE=$(grep "^version:" "$PUBSPEC_FILE")

# Extract version and build number
# Format: version: X.Y.Z+BUILD
VERSION_WITH_BUILD=$(echo "$VERSION_LINE" | sed 's/version: //')
VERSION=$(echo "$VERSION_WITH_BUILD" | cut -d'+' -f1)
BUILD=$(echo "$VERSION_WITH_BUILD" | cut -d'+' -f2)

# Increment build number
NEW_BUILD=$((BUILD + 1))
NEW_VERSION="$VERSION+$NEW_BUILD"

# Update pubspec.yaml
sed -i.bak "s/^version: .*/version: $NEW_VERSION/" "$PUBSPEC_FILE"
rm -f "$PUBSPEC_FILE.bak"

echo "✅ Build number updated: $VERSION_WITH_BUILD → $NEW_VERSION"
