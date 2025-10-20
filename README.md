# InYourFace - macOS Calendar Reminder App

> Never miss a meeting again with unmissable, full-screen calendar alerts.

![macOS](https://img.shields.io/badge/macOS-12.0+-blue)
![Swift](https://img.shields.io/badge/Swift-5.9+-orange)
![SwiftUI](https://img.shields.io/badge/SwiftUI-4.0+-green)

## Overview

InYourFace is a native macOS application that displays unmissable, full-screen alerts for upcoming calendar events. Designed for people with ADHD, focus issues, or anyone who gets deeply absorbed in their work and loses track of time.

### Key Features

- 🔔 **Full-Screen Alerts** - Impossible to miss, blocks your view until acknowledged
- 📅 **Google Calendar Integration** - Seamless sync with your Google Calendar
- 🎥 **Meeting Link Detection** - Automatically detects and joins video calls (Zoom, Meet, Teams, etc.)
- ⏰ **Smart Snoozing** - Flexible snooze options (1 min, 5 min, until event)
- 🎨 **Beautiful UI** - Native macOS design with dark mode support
- 🔒 **Privacy First** - All data processed locally, OAuth 2.0 with PKCE
- ⚡ **Lightweight** - Minimal resource usage, runs in menu bar

## Screenshots

[Coming Soon]

## Installation

### Requirements

- macOS 12.0 (Monterey) or later
- Google account with Google Calendar access
- Internet connection for calendar sync

### Download

1. Download the latest release from the [Releases](https://github.com/yourusername/inyourface/releases) page
2. Drag InYourFace.app to your Applications folder
3. Double-click to launch
4. Grant Accessibility permission when prompted (required for full-screen alerts)

### Build from Source

```bash
# Clone the repository
git clone https://github.com/yourusername/inyourface.git
cd inyourface

# Open in Xcode
open InYourFaceApp.xcodeproj

# Configure Google OAuth (see Setup section)

# Build and run
# Cmd+R in Xcode
```

## Setup

### Google Calendar API Configuration

To use this app, you'll need to create a Google Cloud project and enable the Calendar API:

1. **Create a Google Cloud Project**
   - Go to [Google Cloud Console](https://console.cloud.google.com)
   - Create a new project (or select existing)

2. **Enable Google Calendar API**
   - Navigate to "APIs & Services" > "Library"
   - Search for "Google Calendar API"
   - Click "Enable"

3. **Create OAuth 2.0 Credentials**
   - Go to "APIs & Services" > "Credentials"
   - Click "Create Credentials" > "OAuth client ID"
   - Select "Desktop app" as application type
   - Name it "InYourFace" (or your preference)
   - Download the JSON configuration

4. **Configure the App**
   - Open `InYourFaceApp/Sources/App/Config.swift`
   - Replace `YOUR_GOOGLE_CLIENT_ID` with your actual Client ID
   - Update the `redirectURI` with your client ID

```swift
static let googleClientId = "YOUR_CLIENT_ID.apps.googleusercontent.com"
static let redirectURI = "com.googleusercontent.apps.YOUR_CLIENT_ID:/oauth2redirect"
```

## Usage

### First Launch

1. Launch InYourFace from Applications
2. Click "Sign in with Google"
3. Authorize calendar access in your browser
4. Return to the app - sync will start automatically

### Daily Use

- **Menu Bar**: Click the icon to see upcoming events
- **Alerts**: Full-screen alerts appear before events
- **Actions**:
  - **Join**: Opens meeting link directly
  - **OK**: Dismisses the alert
  - **Snooze**: Postpones alert (1 min, 5 min, or until event)

### Settings

Access settings via Menu Bar Icon → Preferences:

- **General**: Default alert timing, theme, sounds
- **Calendars**: Choose which calendars to monitor
- **Filters**: Filter by event type, keywords
- **Accounts**: Manage Google account connection

## Documentation

Comprehensive documentation is available in the `/Documentation` folder:

- [Architecture](./InYourFaceApp/Documentation/architecture.md) - System architecture and technical design
- [Data Models](./InYourFaceApp/Documentation/data-models.md) - Complete data model reference
- [Security & Privacy](./InYourFaceApp/Documentation/security.md) - Security implementation and privacy policy
- [Development Plan](./plan.md) - Project roadmap and implementation phases

## Project Structure

```
InYourFaceApp/
├── Sources/
│   ├── App/              # App entry point and configuration
│   ├── Models/           # Data models (events, alerts, etc.)
│   ├── Views/            # SwiftUI views
│   ├── Managers/         # Business logic (AlertManager, etc.)
│   ├── Services/         # External services (Calendar API)
│   └── Utilities/        # Helper classes (Keychain, etc.)
├── Resources/            # Assets, sounds, icons
├── Tests/                # Unit and integration tests
└── Documentation/        # Technical documentation
```

## Development

### Tech Stack

- **UI**: SwiftUI 4.0+ with AppKit for window management
- **Persistence**: SwiftData for local caching
- **Authentication**: OAuth 2.0 with PKCE
- **Networking**: URLSession with Google Calendar API v3
- **Reactive**: Combine framework
- **Security**: Keychain for token storage

### Building

```bash
# Install dependencies (if any)
# Currently no external dependencies

# Build
xcodebuild -scheme InYourFaceApp -configuration Debug

# Run tests
xcodebuild test -scheme InYourFaceApp
```

### Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Privacy & Security

InYourFace takes your privacy seriously:

- ✅ **No data collection** - Zero analytics or tracking
- ✅ **Local processing** - All data stays on your device
- ✅ **Encrypted storage** - SwiftData + Keychain encryption
- ✅ **OAuth 2.0 with PKCE** - Secure Google authentication
- ✅ **Read-only access** - Can only read calendar, not modify
- ✅ **GDPR & CCPA compliant** - Full data export and deletion

See [Security Documentation](./InYourFaceApp/Documentation/security.md) for details.

## Roadmap

### v1.0 (MVP) - Current
- [x] Google Calendar integration
- [x] Full-screen alerts
- [x] Meeting link detection
- [x] Snooze functionality
- [ ] Basic settings panel
- [ ] Menu bar app

### v1.1 (Enhancements)
- [ ] Multiple Google accounts
- [ ] Custom alert sounds
- [ ] Keyboard shortcuts
- [ ] Focus mode integration

### v2.0 (Advanced)
- [ ] iCloud Calendar support
- [ ] Outlook integration
- [ ] AI-powered meeting prep
- [ ] Apple Watch companion app

## FAQ

**Q: Why does it need Accessibility permission?**
A: To display alerts on top of all other windows (full-screen overlay).

**Q: Can it modify my calendar?**
A: No, it has read-only access to your calendar.

**Q: Does it work offline?**
A: Yes, cached events will still trigger alerts. New events require internet.

**Q: Will it drain my battery?**
A: No, it uses minimal resources and efficient polling (5-minute intervals).

**Q: Can I use it with Outlook/iCloud?**
A: Not yet, but it's on the roadmap for v2.0.

## Support

- **Issues**: Report bugs via [GitHub Issues](https://github.com/yourusername/inyourface/issues)
- **Discussions**: Ask questions in [GitHub Discussions](https://github.com/yourusername/inyourface/discussions)
- **Email**: support@inyourface.app

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Inspired by [In Your Face](https://www.inyourface.app/) by Josef Zoller
- Built with ❤️ for people who lose track of time
- Special thanks to the ADHD community for feedback

---

**Made with Swift and SwiftUI** | [Website](https://inyourface.app) | [Privacy Policy](./PRIVACY.md)
