#!/bin/bash

# Script to upload AAB to Google Play Console via Gradle Play Publisher
# Usage: ./scripts/upload_to_playstore.sh [dev|prod]
#
# Environment variables (set by Makefile):
#   SECRETS_PATH - Path to secrets directory
#   GOOGLE_PLAY_SERVICE_ACCOUNT - Service account JSON filename

set -e  # Exit on error

ENV_TYPE=${1:-dev}

# Use environment variables from Makefile, with fallback defaults
SECRETS_PATH=${SECRETS_PATH:-"../../../secrets"}
GOOGLE_PLAY_SERVICE_ACCOUNT=${GOOGLE_PLAY_SERVICE_ACCOUNT:-"google-play-service-account.json"}

if [ "$ENV_TYPE" = "prod" ]; then
    SERVICE_ACCOUNT_JSON="${SECRETS_PATH}/${GOOGLE_PLAY_SERVICE_ACCOUNT}"
    echo "📤 Uploading PRODUCTION AAB to Google Play Internal Testing..."
else
    SERVICE_ACCOUNT_JSON="${SECRETS_PATH}/${GOOGLE_PLAY_SERVICE_ACCOUNT}"
    echo "📤 Uploading AAB to Google Play Internal Testing..."
fi

# Check service account file exists
if [ ! -f "$SERVICE_ACCOUNT_JSON" ]; then
    echo "❌ Error: Service account JSON not found: $SERVICE_ACCOUNT_JSON"
    echo ""
    echo "📋 Setup instructions:"
    echo "  1. Go to https://console.cloud.google.com/"
    echo "  2. Enable Google Play Android Developer API"
    echo "  3. Create Service Account with 'Release to internal testing' permission"
    echo "  4. Download JSON key"
    echo "  5. Save as: $SERVICE_ACCOUNT_JSON"
    echo ""
    echo "📖 See README.md for detailed setup guide"
    exit 1
fi

# Navigate to android directory and run Gradle upload
cd android

# Run Gradle Play Publisher plugin
# publishBundle task uploads the AAB file to Google Play Console
./gradlew publishBundle \
    --no-daemon \
    -PserviceAccountJson="../../$SERVICE_ACCOUNT_JSON"

echo ""
echo "✅ Upload complete! Check Google Play Console for processing status."
echo "🔗 https://play.google.com/console"
