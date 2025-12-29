# Universal Flutter Mobile Makefile Template

A production-ready, reusable Makefile system for Flutter mobile app projects with automated builds, version management, and deployment to TestFlight and Google Play.

## Features

- **Automated Version Management**: Bump build numbers, patch, minor, and major versions
- **Cross-Platform Builds**: iOS (IPA), Android (AAB/APK)
- **Environment Separation**: Development (.env) and Production (.env.production)
- **Automated Uploads**: TestFlight via App Store Connect API, Play Console via Gradle Play Publisher
- **Flexible Configuration**: Support for both .env files and BUILD_VARS
- **Universal & Reusable**: Drop into any Flutter project with minimal setup

## Quick Start

### 1. Copy Template to Your Project

```bash
# Copy all files to your Flutter app directory
cp -r templates/mobile-makefile/* /path/to/your/flutter/app/

# Navigate to your app directory
cd /path/to/your/flutter/app/
```

### 2. Rename Makefile

```bash
# Rename the template to actual Makefile
mv Makefile.template Makefile
```

### 3. Configure Your Project

```bash
# Create configuration file
cp .makerc.example .makerc

# Edit .makerc with your app details
nano .makerc  # or use your preferred editor
```

Edit `.makerc` and set at minimum:
- `APP_NAME` - Your app name (shown in help text)
- `BUILD_VARS_DEV` - Development build variables
- `BUILD_VARS_PROD` - Production build variables

### 4. Set Up Environment (Optional)

If you prefer using `.env` files instead of BUILD_VARS:

```bash
# Create environment file
cp .env.example .env

# Edit with your development credentials
nano .env

# For production
cp .env.production.example .env.production
nano .env.production
```

### 5. Test the Setup

```bash
make help                    # Show all available commands
make clean                   # Clean build cache
make build-android-apk       # Build Android APK for testing
```

## Configuration Options

### Using .makerc

The `.makerc` file is the central configuration file. Key settings:

```bash
# App information
APP_NAME="Your Mobile App"

# Build variables (used if no .env file)
BUILD_VARS_DEV="API_URL=https://dev.api.com API_KEY=dev123"
BUILD_VARS_PROD="API_URL=https://api.com API_KEY=prod456"

# Paths
SECRETS_PATH="../../../secrets"  # Adjust for your project structure

# Optional features
ENABLE_TESTFLIGHT_UPLOAD=true
ENABLE_PLAYSTORE_UPLOAD=true
```

### Using .env Files

Create `.env` for development and `.env.production` for production:

```bash
# .env (development)
API_URL=https://dev-api.example.com
API_KEY=dev_key_123
FEATURE_FLAG_NEW_UI=true

# App Store Connect credentials (for iOS upload)
APP_STORE_CONNECT_API_KEY_ID=Y93L5S7M96
APP_STORE_CONNECT_ISSUER_ID=your-issuer-uuid
```

**Priority**: If `.env` file exists, it takes precedence over `BUILD_VARS` in `.makerc`.

### Accessing Variables in Flutter

Variables from `.env` or `BUILD_VARS` are passed as `--dart-define` flags:

```dart
// In your Dart code
const String apiUrl = String.fromEnvironment('API_URL', defaultValue: 'https://fallback.com');
const String apiKey = String.fromEnvironment('API_KEY');
```

## iOS Setup (TestFlight Upload)

### 1. Create App Store Connect API Key

1. Go to https://appstoreconnect.apple.com/access/api
2. Click "+" to create a new API Key
3. Name: "CI/CD Upload Key"
4. Role: "Developer" or "App Manager"
5. Download the `.p8` file
6. Note your **Key ID** and **Issuer ID**

### 2. Save API Key File

```bash
# Create secrets directory (adjust path based on your .makerc SECRETS_PATH)
mkdir -p ../../../secrets

# Copy the .p8 file (filename MUST match the Key ID)
cp ~/Downloads/AuthKey_Y93L5S7M96.p8 ../../../secrets/
```

**IMPORTANT**: The filename must be `AuthKey_{YOUR_KEY_ID}.p8`

### 3. Add Credentials to .env

```bash
# In .env and .env.production
APP_STORE_CONNECT_API_KEY_ID=Y93L5S7M96
APP_STORE_CONNECT_ISSUER_ID=12345678-abcd-1234-abcd-123456789abc
```

### 4. Test Upload

```bash
make build-ios               # Build IPA
make upload-testflight       # Upload to TestFlight
# or
make release-ios             # Build + upload in one command
```

## Android Setup (Play Console Upload)

### 1. Create Keystore (for Release Signing)

```bash
# Generate keystore
keytool -genkey -v -keystore ~/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload

# Create key.properties file
cat > android/key.properties << EOF
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=upload
storeFile=/Users/you/upload-keystore.jks
EOF
```

**Security**: Add `android/key.properties` to `.gitignore`!

### 2. Set Up Google Play API Access

#### Step 1: Create Google Cloud Project
1. Go to https://console.cloud.google.com/
2. Create a new project or select existing
3. Enable **Google Play Android Developer API**

#### Step 2: Create Service Account
1. Go to **IAM & Admin** → **Service Accounts**
2. Click "Create Service Account"
3. Name: "Play Console Upload"
4. Click "Create and Continue"
5. Role: Leave blank for now
6. Click "Done"
7. Click on the created service account
8. Go to "Keys" tab → "Add Key" → "Create new key"
9. Choose JSON format
10. Download the JSON file

#### Step 3: Grant Permissions in Play Console
1. Go to https://play.google.com/console/
2. Select your app
3. Go to **Settings** → **API access**
4. Click "Link" next to the service account you created
5. Grant access with permission: **Release to internal testing track**

#### Step 4: Save Service Account JSON

```bash
# Save to secrets directory
cp ~/Downloads/google-play-service-account-xxxxx.json \
   ../../../secrets/google-play-service-account.json

# For production (optional, separate account recommended)
cp ~/Downloads/google-play-service-account-prod-xxxxx.json \
   ../../../secrets/google-play-service-account-prod.json
```

### 3. Configure Gradle Play Publisher

Add to `android/build.gradle` (app level):

```gradle
plugins {
    id "com.github.triplet.play" version "3.8.4"
}

play {
    serviceAccountCredentials.set(file(project.properties['serviceAccountJson'] ?: 'missing.json'))
    track.set("internal")
    defaultToAppBundles.set(true)
}
```

### 4. Test Upload

```bash
make build-android-bundle    # Build AAB
make upload-playstore        # Upload to Play Console
# or
make release-android         # Build + upload in one command
```

## Common Workflows

### Development Testing

```bash
# iOS - run on device
make run-device

# Android - build and install APK
make build-android-apk
adb install build/app/outputs/apk/release/app-release.apk
```

### Internal Testing Release

```bash
# Both platforms (development credentials)
make release

# iOS only
make release-ios

# Android only
make release-android
```

### Version Bumps

```bash
# Increment build number: 0.0.1+5 → 0.0.1+6
make bump-build

# Patch version: 0.0.1+5 → 0.0.2+1
make bump-patch
make release-patch           # Bump + build + upload both platforms

# Minor version: 0.1.0+5 → 0.2.0+1
make bump-minor
make release-minor           # Bump + build + upload both platforms

# Major version: 1.0.0+5 → 2.0.0+1
make bump-major
```

### Production Release

```bash
# IMPORTANT: Set up .env.production first!

# Both platforms (production credentials)
make release-prod

# iOS only (App Store)
make release-ios-prod

# Android only (Play Store)
make release-android-prod
```

### Clean Build

```bash
# Clean + rebuild
make build-ios-clean
make build-android-clean
```

## Troubleshooting

### iOS Upload Fails

**Error**: "API key file not found"
- Check filename matches: `AuthKey_{KEY_ID}.p8`
- Verify SECRETS_PATH in `.makerc`
- Ensure .p8 file exists in secrets directory

**Error**: "Invalid credentials"
- Verify Key ID and Issuer ID in `.env`
- Check API key has proper role (Developer/App Manager)
- Ensure API key is still active in App Store Connect

### Android Upload Fails

**Error**: "Service account JSON not found"
- Check file exists at path in SECRETS_PATH
- Verify filename in `.makerc` matches actual file

**Error**: "Insufficient permissions"
- Check service account is linked in Play Console
- Verify permissions include "Release to internal testing"
- May need "Edit store listing" permission

**Error**: "Build uses debug signing"
- Create `android/key.properties` file
- Verify keystore path and passwords
- See Android Setup section above

### Build Variables Not Working

**Problem**: App uses default values instead of .env variables

**Solution**:
1. Check `.env` file exists in same directory as Makefile
2. Verify no typos in variable names
3. Test variable reading:
   ```bash
   make -s dart-defines ENV=dev
   ```
4. In Dart code, use `String.fromEnvironment('VAR_NAME')`

### Version Not Incrementing

**Problem**: `pubspec.yaml` version unchanged after bump

**Solution**:
1. Check `pubspec.yaml` has version in format: `version: X.Y.Z+BUILD`
2. Ensure scripts have execute permission:
   ```bash
   chmod +x scripts/*.sh
   ```
3. Run scripts directly to see errors:
   ```bash
   ./scripts/bump_build.sh
   ```

## Project Structure

```
your-flutter-app/
├── Makefile                      # Main build automation (from Makefile.template)
├── .makerc                       # Project configuration (gitignore this if sensitive)
├── .env                          # Development environment (gitignored)
├── .env.production               # Production environment (gitignored)
├── scripts/
│   ├── bump_build.sh            # Increment build number
│   ├── bump_version.sh          # Semantic version bumping
│   └── upload_to_playstore.sh   # Play Console upload
├── android/
│   ├── key.properties           # Release signing config (gitignored)
│   └── build.gradle             # Configure Gradle Play Publisher
├── ios/
│   └── ...
└── pubspec.yaml                 # Version: X.Y.Z+BUILD
```

## Security Best Practices

### What to Gitignore

Add to `.gitignore`:
```
.env
.env.production
.makerc                # If it contains sensitive defaults
android/key.properties
secrets/
*.jks
*.p8
*.json                 # Service account JSONs
```

### What to Commit

Keep in git:
```
Makefile
.makerc.example
.env.example
.env.production.example
scripts/
README.md
```

### Credential Management

- **Never commit** `.env`, `.env.production`, or API keys
- Use **separate credentials** for dev and prod
- Use **different service accounts** for CI/CD vs manual
- **Rotate keys** regularly
- Consider **git-crypt** or **BlackBox** for team secrets
- Enable **2FA** on all store accounts

## Advanced Usage

### CI/CD Integration

```bash
# Example GitHub Actions workflow
- name: Build and Release iOS
  run: |
    cp .env.example .env
    # Set credentials from secrets
    echo "APP_STORE_CONNECT_API_KEY_ID=${{ secrets.IOS_API_KEY }}" >> .env
    make release-ios-prod
```

### Custom Build Flags

Modify `dart-defines` target in Makefile to add custom logic:

```makefile
dart-defines:
    # Add custom flags based on conditions
    @echo -n "--dart-define=BUILD_NUMBER=$(shell git rev-parse --short HEAD) "
    # ... rest of existing logic
```

### Multiple Environments

Create additional env files:
```bash
.env.staging
.env.qa
```

Add targets in Makefile:
```makefile
build-ios-staging:
    @$(MAKE) build-ios ENV_FILE=.env.staging
```

## FAQ

**Q: Can I use this without .env files?**
A: Yes! Set `BUILD_VARS_DEV` and `BUILD_VARS_PROD` in `.makerc` instead.

**Q: Do I need both iOS and Android setup?**
A: No, set up only what you need. Disable unused platforms in `.makerc`.

**Q: Can I use this in a monorepo?**
A: Yes, adjust `SECRETS_PATH` in `.makerc` to point to your shared secrets directory.

**Q: How do I add more build variables?**
A: Add to `.env` file or `BUILD_VARS_*` in `.makerc`. Access in Dart with `String.fromEnvironment()`.

**Q: Can I customize the Makefile?**
A: Absolutely! It's designed to be extended. Add custom targets as needed.

## Support & Contributing

This is a template designed for reuse across projects. Customize it for your needs!

### Common Customizations
- Add custom build targets
- Modify upload destinations (beta vs production tracks)
- Add code signing automation
- Integrate with your CI/CD pipeline
- Add custom version number formats

## License

Free to use and modify for your projects.

## Credits

Based on production Makefile from Freediving Training Platform project.
