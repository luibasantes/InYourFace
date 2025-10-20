# InYourFace App - Setup Guide

This guide will walk you through setting up the development environment and configuring the necessary services for the InYourFace macOS app.

## Prerequisites

### System Requirements
- macOS 13.0 (Ventura) or later
- Xcode 15.0 or later
- Swift 5.9 or later
- Active internet connection

### Accounts Needed
- Apple Developer Account (free tier is fine for development)
- Google Account (for Calendar API)
- Google Cloud Console access

---

## Step 1: Install Development Tools

### 1.1 Install Xcode

If you don't have Xcode installed:

```bash
# Install from Mac App Store, or:
xcode-select --install
```

### 1.2 Verify Installation

```bash
swift --version
# Should show Swift 5.9 or later

xcodebuild -version
# Should show Xcode 15.0 or later
```

---

## Step 2: Clone and Configure Project

### 2.1 Clone Repository

```bash
git clone https://github.com/yourusername/inyourface.git
cd inyourface
```

### 2.2 Review Project Structure

```bash
tree -L 2 InYourFaceApp/
```

You should see:
```
InYourFaceApp/
├── Sources/
│   ├── App/
│   ├── Models/
│   ├── Views/
│   ├── Managers/
│   ├── Services/
│   └── Utilities/
├── Tests/
├── Resources/
└── Documentation/
```

---

## Step 3: Google Calendar API Setup

### 3.1 Create Google Cloud Project

1. **Navigate to Google Cloud Console**
   - Go to [https://console.cloud.google.com](https://console.cloud.google.com)
   - Sign in with your Google account

2. **Create New Project**
   - Click the project dropdown at the top
   - Click "New Project"
   - Name: "InYourFace"
   - Click "Create"
   - Wait for project creation (may take 30 seconds)

### 3.2 Enable Google Calendar API

1. **Navigate to API Library**
   - In the left sidebar: "APIs & Services" → "Library"
   - Or go directly: [API Library](https://console.cloud.google.com/apis/library)

2. **Enable Calendar API**
   - Search for "Google Calendar API"
   - Click on the result
   - Click "Enable"
   - Wait for activation

### 3.3 Configure OAuth Consent Screen

1. **Navigate to OAuth Consent**
   - Left sidebar: "APIs & Services" → "OAuth consent screen"

2. **Select User Type**
   - Choose "External" (unless you have Google Workspace)
   - Click "Create"

3. **Fill App Information**
   - **App name**: InYourFace
   - **User support email**: Your email
   - **App logo**: (optional, can add later)
   - **Developer contact**: Your email
   - Click "Save and Continue"

4. **Add Scopes**
   - Click "Add or Remove Scopes"
   - Search for "Google Calendar API"
   - Select:
     - `.../auth/calendar.readonly`
     - `.../auth/calendar.events.readonly`
   - Click "Update"
   - Click "Save and Continue"

5. **Test Users** (for development)
   - Click "Add Users"
   - Add your Google email address
   - Click "Save and Continue"

6. **Review and Confirm**
   - Review your settings
   - Click "Back to Dashboard"

### 3.4 Create OAuth Credentials

1. **Navigate to Credentials**
   - Left sidebar: "APIs & Services" → "Credentials"

2. **Create OAuth Client ID**
   - Click "Create Credentials" → "OAuth client ID"

3. **Configure Client**
   - **Application type**: Desktop app
   - **Name**: InYourFace macOS App
   - Click "Create"

4. **Download Credentials**
   - A dialog will appear with your Client ID and Client Secret
   - Click "Download JSON"
   - Save the file (you'll need the Client ID from it)

### 3.5 Configure App with Credentials

1. **Open the downloaded JSON file**
   ```json
   {
     "installed": {
       "client_id": "123456789-abcdefg.apps.googleusercontent.com",
       "project_id": "inyourface-123456",
       "auth_uri": "https://accounts.google.com/o/oauth2/auth",
       "token_uri": "https://oauth2.googleapis.com/token",
       ...
     }
   }
   ```

2. **Copy the Client ID**
   - It looks like: `123456789-abcdefg.apps.googleusercontent.com`

3. **Update Config.swift**
   ```bash
   open InYourFaceApp/Sources/App/Config.swift
   ```

4. **Replace placeholders**:
   ```swift
   // BEFORE:
   static let googleClientId = "YOUR_GOOGLE_CLIENT_ID.apps.googleusercontent.com"
   static let redirectURI = "com.googleusercontent.apps.YOUR_CLIENT_ID:/oauth2redirect"

   // AFTER (using your actual Client ID):
   static let googleClientId = "123456789-abcdefg.apps.googleusercontent.com"
   static let redirectURI = "com.googleusercontent.apps.123456789-abcdefg:/oauth2redirect"
   ```

---

## Step 4: Xcode Project Setup

### 4.1 Create Xcode Project

Since we're using Swift Package Manager, you can either:

**Option A: Open in Xcode directly**
```bash
cd InYourFaceApp
swift package generate-xcodeproj
open InYourFaceApp.xcodeproj
```

**Option B: Use Xcode to create a new macOS App**
1. Open Xcode
2. File → New → Project
3. Select macOS → App
4. Product Name: InYourFaceApp
5. Interface: SwiftUI
6. Language: Swift
7. Create

Then manually copy the source files from `InYourFaceApp/Sources` into your project.

### 4.2 Configure Signing & Capabilities

1. **Select Project in Navigator**
   - Click "InYourFaceApp" in the left sidebar

2. **Select Target**
   - Select "InYourFaceApp" under Targets

3. **Signing & Capabilities Tab**
   - Enable "Automatically manage signing"
   - Select your Apple ID team
   - Or choose "Personal Team" (free)

4. **Add Capabilities**
   - Click "+ Capability"
   - Add "App Sandbox"
   - Under "App Sandbox", enable:
     - ☑️ Outgoing Connections (Client)
     - ☑️ User Selected Files (Read/Write)

5. **Hardened Runtime**
   - Select "Hardened Runtime" capability
   - Under "Runtime Exceptions", ensure nothing is checked (for security)

### 4.3 Configure Entitlements

The entitlements file should be automatically created. Verify it contains:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.security.app-sandbox</key>
    <true/>
    <key>com.apple.security.network.client</key>
    <true/>
    <key>keychain-access-groups</key>
    <array>
        <string>$(AppIdentifierPrefix)com.inyourface.app</string>
    </array>
</dict>
</plist>
```

---

## Step 5: Build and Run

### 5.1 Build the Project

```bash
# From command line:
cd InYourFaceApp
swift build

# Or in Xcode:
# Press Cmd+B
```

### 5.2 Run the App

```bash
# From command line:
swift run

# Or in Xcode:
# Press Cmd+R
```

### 5.3 Grant Permissions

On first run, macOS will ask for permissions:

1. **Internet Access**: Automatically granted (via entitlements)

2. **Accessibility Permission** (for full-screen alerts):
   - System Settings → Privacy & Security → Accessibility
   - Click the lock to make changes
   - Enable "InYourFaceApp"

---

## Step 6: Test Authentication

### 6.1 Sign In with Google

1. Launch the app
2. Click "Sign in with Google"
3. Browser will open → Google login page
4. Sign in with your test account
5. Grant calendar access permissions
6. You'll be redirected back to the app

### 6.2 Verify Sync

After authentication:
- App should start syncing calendar events
- Check the console for sync logs
- Menu bar icon should appear

---

## Step 7: Verify Installation

### 7.1 Check Keychain

```bash
# Verify OAuth tokens are stored securely
security find-generic-password -s "com.inyourface.accessToken"
# Should show keychain entry (without revealing the actual token)
```

### 7.2 Check Local Database

```bash
# SwiftData files are stored in:
~/Library/Containers/com.inyourface.app/Data/Library/Application Support/
```

### 7.3 Test Alert

1. Create a test event in Google Calendar (2 minutes from now)
2. Wait for sync (up to 5 minutes)
3. Alert should appear 1 minute before event

---

## Troubleshooting

### Issue: "OAuth Error: redirect_uri_mismatch"

**Solution**:
- Double-check the redirect URI in Config.swift matches exactly what's in Google Cloud Console
- Format should be: `com.googleusercontent.apps.YOUR_CLIENT_ID:/oauth2redirect`

### Issue: "Calendar events not syncing"

**Solutions**:
1. Check internet connection
2. Verify API is enabled in Google Cloud Console
3. Check OAuth token in Keychain
4. Look for errors in Xcode console

### Issue: "Accessibility permission not working"

**Solutions**:
1. Completely quit the app
2. Remove from Accessibility list in System Settings
3. Re-add and grant permission
4. Restart the app

### Issue: "Build errors about missing frameworks"

**Solution**:
- Ensure you're using macOS 13.0+ and Xcode 15.0+
- Clean build folder: Cmd+Shift+K
- Rebuild: Cmd+B

---

## Next Steps

After successful setup:

1. **Read the Documentation**
   - [Architecture](./InYourFaceApp/Documentation/architecture.md)
   - [Data Models](./InYourFaceApp/Documentation/data-models.md)
   - [Security](./InYourFaceApp/Documentation/security.md)

2. **Run Tests**
   ```bash
   swift test
   # Or Cmd+U in Xcode
   ```

3. **Start Development**
   - Check the [Development Plan](./plan.md)
   - Pick a feature to implement
   - Create a feature branch

4. **Join the Community**
   - Star the repository
   - Report issues
   - Contribute improvements

---

## Development Workflow

### Daily Development

```bash
# 1. Pull latest changes
git pull origin main

# 2. Create feature branch
git checkout -b feature/my-feature

# 3. Make changes
# Edit code in Xcode

# 4. Test
swift test

# 5. Commit
git add .
git commit -m "Add my feature"

# 6. Push
git push origin feature/my-feature

# 7. Create Pull Request
# On GitHub
```

### Before Committing

- [ ] Code compiles without warnings
- [ ] All tests pass
- [ ] No secrets in code (check Config.swift)
- [ ] Follow Swift style guide
- [ ] Update documentation if needed

---

## Resources

- [Swift Documentation](https://docs.swift.org)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [Google Calendar API Reference](https://developers.google.com/calendar/api/v3/reference)
- [macOS Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/macos)

---

## Support

If you encounter issues:

1. Check this guide again
2. Search [GitHub Issues](https://github.com/yourusername/inyourface/issues)
3. Create a new issue with:
   - macOS version
   - Xcode version
   - Steps to reproduce
   - Error messages
   - Screenshots

Happy coding! 🚀
