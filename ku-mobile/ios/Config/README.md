# iOS Configuration Files

This directory contains configuration files for iOS build settings.

## Google Client ID Configuration

### Setup Instructions

1. Copy the example file:

   ```bash
   cp ios/Config/GoogleClientId.xcconfig.example ios/Config/GoogleClientId.xcconfig
   ```

2. Edit `GoogleClientId.xcconfig` and replace `YOUR_GOOGLE_CLIENT_ID_HERE` with your actual Google Client ID:
   ```
   GOOGLE_CLIENT_ID = com.googleusercontent.apps.YOUR-ACTUAL-CLIENT-ID
   ```

### Important Notes

- **DO NOT commit `GoogleClientId.xcconfig` to git** - it contains sensitive information
- The `.example` file is safe to commit and serves as a template for other developers
- The Google Client ID is used in `Info.plist` for Google Sign-In URL scheme configuration

### How It Works

The `GoogleClientId.xcconfig` file is included in:

- `ios/Flutter/Debug.xcconfig`
- `ios/Flutter/Release.xcconfig`

The value is then used in `Info.plist` via the `$(GOOGLE_CLIENT_ID)` variable.
