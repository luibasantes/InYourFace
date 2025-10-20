import Foundation

/// Application configuration constants
enum Config {

    // MARK: - Google OAuth Configuration

    /// Google OAuth Client ID (replace with your actual client ID from Google Cloud Console)
    /// To get this:
    /// 1. Go to https://console.cloud.google.com
    /// 2. Create a new project (or select existing)
    /// 3. Enable Google Calendar API
    /// 4. Create OAuth 2.0 credentials (Desktop app)
    /// 5. Copy the Client ID here
    static let googleClientId = "YOUR_GOOGLE_CLIENT_ID.apps.googleusercontent.com"

    /// OAuth redirect URI for desktop app
    static let redirectURI = "com.googleusercontent.apps.YOUR_CLIENT_ID:/oauth2redirect"

    /// OAuth scopes requested
    static let googleScopes = [
        "https://www.googleapis.com/auth/calendar.readonly",
        "https://www.googleapis.com/auth/calendar.events.readonly"
    ]

    // MARK: - API Configuration

    /// Google Calendar API base URL
    static let calendarAPIBaseURL = "https://www.googleapis.com/calendar/v3"

    /// API timeout interval
    static let apiTimeout: TimeInterval = 30

    // MARK: - Alert Configuration

    /// Default lead time before event (in seconds)
    static let defaultLeadTime: TimeInterval = 60  // 1 minute

    /// Minimum lead time allowed
    static let minimumLeadTime: TimeInterval = 10  // 10 seconds

    /// Maximum lead time allowed
    static let maximumLeadTime: TimeInterval = 3600  // 1 hour

    // MARK: - Sync Configuration

    /// Default sync interval (in seconds)
    static let defaultSyncInterval: TimeInterval = 300  // 5 minutes

    /// Event fetch window (days ahead)
    static let eventFetchWindowDays = 7

    /// Event retention days (days in past to keep)
    static let eventRetentionDays = 7

    // MARK: - App Information

    /// App version
    static var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }

    /// App build number
    static var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    /// App bundle identifier
    static var bundleIdentifier: String {
        Bundle.main.bundleIdentifier ?? "com.inyourface.app"
    }

    // MARK: - Debug Configuration

    #if DEBUG
    static let debugLoggingEnabled = true
    static let mockAPIResponses = false
    #else
    static let debugLoggingEnabled = false
    static let mockAPIResponses = false
    #endif
}
