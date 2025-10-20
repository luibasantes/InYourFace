# InYourFace App - System Architecture

## Overview

InYourFace is a native macOS application built with Swift and SwiftUI that provides unmissable calendar event reminders. This document outlines the complete system architecture, component interactions, and technical design decisions.

---

## Architecture Principles

### 1. **Clean Architecture**
- Clear separation of concerns across layers
- Domain logic independent of frameworks and UI
- Testable components with dependency injection

### 2. **MVVM Pattern**
- **Model**: Data structures and business logic
- **View**: SwiftUI views (declarative UI)
- **ViewModel**: Presentation logic and state management

### 3. **Reactive Programming**
- Combine framework for data flow
- Observable objects for state management
- Publisher-Subscriber pattern for event handling

### 4. **Security-First**
- OAuth tokens in Keychain only
- Encrypted local storage
- Minimal permission requests

---

## System Architecture Layers

```
┌─────────────────────────────────────────────────────────────────┐
│                        Presentation Layer                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────┐  │
│  │ Alert Window │  │  Menu Bar    │  │ Settings/Preferences │  │
│  │  (SwiftUI)   │  │  (AppKit)    │  │      (SwiftUI)       │  │
│  └──────────────┘  └──────────────┘  └──────────────────────┘  │
│         ↓                  ↓                      ↓              │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │              View Models (Observable)                     │  │
│  │  - AlertViewModel                                         │  │
│  │  - MenuBarViewModel                                       │  │
│  │  - SettingsViewModel                                      │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
                                ↓
┌─────────────────────────────────────────────────────────────────┐
│                       Business Logic Layer                       │
│  ┌────────────────┐  ┌────────────────┐  ┌─────────────────┐   │
│  │ AlertManager   │  │EventProcessor  │  │ SnoozeManager   │   │
│  │ - Schedule     │  │ - Filter       │  │ - Track         │   │
│  │ - Display      │  │ - Process      │  │ - Reschedule    │   │
│  │ - Dismiss      │  │ - Extract URLs │  │ - Persist       │   │
│  └────────────────┘  └────────────────┘  └─────────────────┘   │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │              MeetingLinkDetector                        │    │
│  │  - Detect video conference platforms                   │    │
│  │  - Extract URLs from event descriptions                │    │
│  │  - Handle deep linking                                 │    │
│  └────────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
                                ↓
┌─────────────────────────────────────────────────────────────────┐
│                          Data Layer                              │
│  ┌────────────────────┐  ┌─────────────────┐  ┌──────────────┐ │
│  │CalendarSyncService │  │  LocalCache     │  │   AuthManager│ │
│  │ - Fetch events     │  │  (SwiftData)    │  │  - OAuth     │ │
│  │ - Watch changes    │  │  - Events       │  │  - Refresh   │ │
│  │ - Sync scheduler   │  │  - Alerts       │  │  - Keychain  │ │
│  └────────────────────┘  └─────────────────┘  └──────────────┘ │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │              Repository Pattern                         │    │
│  │  - EventRepository: Unified event access               │    │
│  │  - AlertRepository: Alert state management             │    │
│  │  - SettingsRepository: User preferences                │    │
│  └────────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
                                ↓
┌─────────────────────────────────────────────────────────────────┐
│                      External Services                           │
│  ┌────────────────────────────────────────────────────────┐    │
│  │         Google Calendar API (v3)                       │    │
│  │  - OAuth 2.0 Authentication                            │    │
│  │  - Events API (List, Get, Watch)                       │    │
│  │  - Push Notifications (Webhooks)                       │    │
│  └────────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
```

---

## Core Components

### 1. Presentation Layer

#### AlertWindow (SwiftUI)
**Responsibility**: Display full-screen alert overlay

**Key Features**:
- Borderless, full-screen window
- Always-on-top priority level
- Background blur effect
- Countdown timer display
- Action buttons (Join, OK, Snooze)

**Implementation Details**:
```swift
class AlertWindow: NSWindow {
    init() {
        super.init(
            contentRect: NSScreen.main!.frame,
            styleMask: [.borderless, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        self.level = .statusBar + 1
        self.isOpaque = false
        self.backgroundColor = .clear
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
    }
}
```

**State Management**:
- Observable alert data
- Countdown timer updates (1 second intervals)
- User interaction events

#### MenuBarApp (AppKit + SwiftUI)
**Responsibility**: Menu bar presence and quick access

**Features**:
- NSStatusItem for menu bar icon
- Popover with upcoming events
- Quick settings access
- Pause/resume notifications

**Menu Items**:
- Upcoming Events (next 3)
- Pause for X minutes
- Preferences
- Quit

#### SettingsView (SwiftUI)
**Responsibility**: User preferences and configuration

**Tabs**:
1. **General**: Default lead time, theme, sounds
2. **Calendars**: Select which calendars to monitor
3. **Filters**: Event type filters, keywords
4. **Accounts**: Google account management
5. **Advanced**: Sync interval, debug options

---

### 2. Business Logic Layer

#### AlertManager
**Responsibility**: Orchestrate alert lifecycle

**Core Methods**:
```swift
class AlertManager: ObservableObject {
    @Published var activeAlert: EventAlert?

    // Schedule alert for future display
    func scheduleAlert(for event: CalendarEvent, leadTime: TimeInterval)

    // Display alert immediately
    func showAlert(_ alert: EventAlert)

    // Dismiss current alert
    func dismissAlert()

    // Snooze alert for duration
    func snoozeAlert(duration: TimeInterval)

    // Check for due alerts (called every second)
    func checkScheduledAlerts()
}
```

**Alert Scheduling**:
- Maintains sorted queue of upcoming alerts
- Timer-based polling (1 second resolution)
- Handles overlapping events
- Manages snooze states

**Alert Priority**:
1. Alerts starting within 1 minute (highest priority)
2. Snoozed alerts that are due
3. Regular scheduled alerts
4. All-day event reminders (lowest priority)

#### EventProcessor
**Responsibility**: Filter and process calendar events

**Core Methods**:
```swift
class EventProcessor {
    // Filter events based on user settings
    func filterEvents(_ events: [CalendarEvent]) -> [CalendarEvent]

    // Check if event should trigger alert
    func shouldShowAlert(for event: CalendarEvent) -> Bool

    // Extract meeting link from event
    func extractMeetingLink(from event: CalendarEvent) -> MeetingLink?

    // Determine event priority
    func calculatePriority(for event: CalendarEvent) -> EventPriority
}
```

**Filtering Rules**:
- Declined events (skip by default)
- All-day events (configurable)
- Calendar inclusion/exclusion
- Keyword-based filters
- Time-based filters (e.g., only work hours)

#### MeetingLinkDetector
**Responsibility**: Extract and identify video conference URLs

**Supported Platforms**:
```swift
enum VideoConferencePlatform: String, CaseIterable {
    case googleMeet = "meet.google.com"
    case zoom = "zoom.us"
    case microsoftTeams = "teams.microsoft.com"
    case webex = "webex.com"
    case slack = "slack.com/app"
    case discord = "discord.gg"
    case whereby = "whereby.com"
    case around = "around.co"
    case jitsi = "meet.jit.si"
    case bluejeans = "bluejeans.com"
    // ... 20+ more platforms
}
```

**Detection Strategy**:
1. Check event `conferenceData` field (Google Calendar native)
2. Parse event description for URLs
3. Match URL patterns against known platforms
4. Extract meeting IDs and passwords

**URL Patterns**:
```swift
// Zoom: https://zoom.us/j/123456789?pwd=abc
// Google Meet: https://meet.google.com/abc-defg-hij
// Teams: https://teams.microsoft.com/l/meetup-join/...
```

#### SnoozeManager
**Responsibility**: Manage snoozed alerts

**Features**:
- Track snoozed alerts with expiry times
- Persist snooze state (survive app restart)
- Reschedule alerts when snooze expires
- Snooze presets: 1 min, 5 min, Until event
- Custom snooze duration

**Data Structure**:
```swift
struct SnoozedAlert: Codable {
    let alertId: UUID
    let eventId: String
    let snoozedAt: Date
    let wakeAt: Date
    let snoozeCount: Int // Track repeated snoozes
}
```

---

### 3. Data Layer

#### CalendarSyncService
**Responsibility**: Synchronize with Google Calendar API

**Sync Strategies**:

**1. Polling (Default)**:
```swift
class PollingStrategy {
    var interval: TimeInterval = 300 // 5 minutes

    func startPolling() {
        Timer.scheduledTimer(withTimeInterval: interval) { _ in
            self.syncEvents()
        }
    }
}
```

**2. Push Notifications (Advanced)**:
```swift
class PushNotificationStrategy {
    // Set up webhook with Google Calendar API
    func setupWebhook() async throws {
        let channel = try await calendarAPI.watchEvents(
            calendarId: "primary",
            webhookURL: "https://your-server.com/webhook"
        )
    }
}
```

**Sync Process**:
1. Fetch events from now to +7 days
2. Compare with local cache (using `etag` or `updated` timestamp)
3. Update local database with changes
4. Notify AlertManager of new/updated events
5. Clean up old events (older than today)

**API Calls**:
```swift
// List events
GET /calendar/v3/calendars/{calendarId}/events
    ?timeMin={now}
    &timeMax={now+7days}
    &singleEvents=true
    &orderBy=startTime

// Watch for changes (push notifications)
POST /calendar/v3/calendars/{calendarId}/events/watch
{
  "id": "unique-channel-id",
  "type": "web_hook",
  "address": "https://your-webhook.com"
}
```

**Error Handling**:
- Network failures: Retry with exponential backoff
- Token expiry: Auto-refresh OAuth token
- Rate limiting: Implement request throttling
- Offline mode: Use cached events only

#### LocalCache (SwiftData)
**Responsibility**: Persistent local storage

**Schema**:

```swift
// Events
@Model
class CachedCalendarEvent {
    @Attribute(.unique) var id: String
    var title: String
    var startTime: Date
    var endTime: Date
    var eventDescription: String?
    var location: String?
    var meetingLinkURL: String?
    var calendarId: String
    var status: String
    var etag: String? // For sync optimization
    var lastSyncedAt: Date
}

// Alerts
@Model
class CachedEventAlert {
    @Attribute(.unique) var id: UUID
    var eventId: String
    var scheduledTime: Date
    var leadTime: TimeInterval
    var snoozedUntil: Date?
    var dismissed: Bool
    var shown: Bool
}

// Settings
@Model
class AppConfiguration {
    var defaultLeadTime: TimeInterval
    var enabledCalendarIds: [String]
    var filterDeclinedEvents: Bool
    var syncInterval: TimeInterval
    var theme: String
}
```

**Queries**:
```swift
// Get upcoming events
@Query(
    filter: #Predicate<CachedCalendarEvent> { event in
        event.startTime > Date() &&
        event.startTime < Date().addingTimeInterval(86400 * 7)
    },
    sort: \.startTime
)
var upcomingEvents: [CachedCalendarEvent]

// Get pending alerts
@Query(
    filter: #Predicate<CachedEventAlert> { alert in
        !alert.dismissed && alert.scheduledTime > Date()
    },
    sort: \.scheduledTime
)
var pendingAlerts: [CachedEventAlert]
```

#### AuthenticationManager
**Responsibility**: OAuth 2.0 flow and token management

**OAuth Flow (PKCE)**:
```swift
class AuthenticationManager: ObservableObject {
    @Published var authState: AuthState = .unauthenticated

    // 1. Start OAuth flow
    func authenticate() async throws {
        let codeVerifier = generateCodeVerifier()
        let codeChallenge = generateCodeChallenge(from: codeVerifier)

        let authURL = buildAuthURL(codeChallenge: codeChallenge)

        // Open system browser
        NSWorkspace.shared.open(authURL)

        // Listen for redirect
        let authCode = try await waitForAuthCode()

        // Exchange code for token
        let tokens = try await exchangeCodeForTokens(
            code: authCode,
            codeVerifier: codeVerifier
        )

        // Store in Keychain
        try saveTokensToKeychain(tokens)

        authState = .authenticated
    }

    // 2. Token refresh (called automatically)
    func refreshAccessToken() async throws {
        let refreshToken = try loadRefreshTokenFromKeychain()
        let newTokens = try await exchangeRefreshToken(refreshToken)
        try saveTokensToKeychain(newTokens)
    }

    // 3. Token validation
    func validateToken() async -> Bool {
        guard let token = currentAccessToken else { return false }

        // Check expiry
        if token.expiresAt < Date() {
            try? await refreshAccessToken()
        }

        return true
    }
}
```

**Keychain Storage**:
```swift
class KeychainHelper {
    // Store OAuth tokens
    func saveToken(_ token: String, for key: KeychainKey) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue,
            kSecValueData as String: token.data(using: .utf8)!,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]

        SecItemAdd(query as CFDictionary, nil)
    }

    // Retrieve token
    func loadToken(for key: KeychainKey) throws -> String? {
        // Implementation
    }

    // Delete all tokens (sign out)
    func clearAllTokens() throws {
        // Implementation
    }
}
```

**Token Refresh Strategy**:
- Proactive: Refresh 5 minutes before expiry
- Reactive: Refresh on 401 Unauthorized response
- Background: Refresh during sync operations

---

## Data Flow Diagrams

### 1. App Launch Flow
```
App Launch
    ↓
Initialize SwiftData Container
    ↓
Load Settings from Local Cache
    ↓
Check Authentication State
    ↓
┌─────────────┬─────────────┐
Authenticated?            Not Authenticated
    ↓                         ↓
Start Calendar Sync      Show Welcome Screen
    ↓                         ↓
Load Events              Prompt for Google Sign-In
    ↓                         ↓
Schedule Alerts          (After Auth) → Start Calendar Sync
    ↓
Show Menu Bar Icon
    ↓
Start Background Timer
```

### 2. Calendar Sync Flow
```
Timer Trigger (Every 5 min)
    ↓
Validate OAuth Token
    ↓
┌─────────────┬─────────────┐
Token Valid?              Token Expired
    ↓                         ↓
Fetch Events             Refresh Token
    ↓                         ↓
Compare with             Fetch Events
Local Cache
    ↓
Identify Changes
(New, Updated, Deleted)
    ↓
Update SwiftData
    ↓
Extract Meeting Links
    ↓
Notify AlertManager
    ↓
Reschedule Alerts
```

### 3. Alert Display Flow
```
Background Timer (1 sec)
    ↓
AlertManager.checkScheduledAlerts()
    ↓
Get Due Alerts
    ↓
┌─────────────┬─────────────┐
No Alerts              Alert Due
    ↓                      ↓
Continue          Check Snooze State
    ↓                      ↓
┌─────────────┬─────────────┐
Snoozed?               Not Snoozed
    ↓                      ↓
Skip                Create Alert Window
    ↓                      ↓
                    Set Window Level (StatusBar + 1)
                           ↓
                    Show Full-Screen Overlay
                           ↓
                    Start Countdown Timer
                           ↓
                    Wait for User Action
                           ↓
        ┌──────────────┬──────────────┬──────────────┐
        OK             Join           Snooze
        ↓              ↓              ↓
    Dismiss        Open URL       Schedule Snooze
        ↓              ↓              ↓
    Mark Shown     Dismiss        Update Alert
```

### 4. Meeting Link Detection Flow
```
Event Synced
    ↓
EventProcessor.processEvent()
    ↓
Check conferenceData field
    ↓
┌─────────────┬─────────────┐
Has conferenceData       No conferenceData
    ↓                         ↓
Extract URL              Parse Description
    ↓                         ↓
Detect Platform          Search for URLs
    ↓                         ↓
                        ┌──────────┬──────────┐
                    Found URL       No URL
                        ↓              ↓
                    Match Pattern   Skip
                        ↓
                    Detect Platform
                        ↓
Store MeetingLink
    ↓
Update Event in Cache
```

---

## Threading & Concurrency

### Main Thread (UI Updates)
- SwiftUI view updates
- Window management
- User interaction handling
- Timer callbacks (for countdown)

### Background Threads (Heavy Operations)
- Network requests (URLSession delegates)
- SwiftData operations (use ModelActor)
- Event processing
- Meeting link detection

### Swift Concurrency (async/await)
```swift
// All API calls use async/await
actor CalendarSyncService {
    func fetchEvents() async throws -> [CalendarEvent] {
        let request = buildRequest()
        let (data, response) = try await URLSession.shared.data(for: request)
        return try parseEvents(from: data)
    }
}

// Update UI on main thread
@MainActor
class AlertViewModel: ObservableObject {
    func updateCountdown() {
        // Safe to update @Published properties
        self.remainingTime = calculateRemainingTime()
    }
}
```

### ModelActor for SwiftData
```swift
@ModelActor
actor EventRepository {
    func saveEvents(_ events: [CalendarEvent]) throws {
        for event in events {
            modelContext.insert(CachedCalendarEvent(from: event))
        }
        try modelContext.save()
    }
}
```

---

## Error Handling

### Error Types
```swift
enum AppError: LocalizedError {
    // Authentication
    case authenticationFailed
    case tokenExpired
    case invalidCredentials

    // Network
    case networkUnavailable
    case apiRequestFailed(statusCode: Int)
    case rateLimitExceeded

    // Data
    case dataCorrupted
    case cacheMiss
    case invalidEventData

    // System
    case permissionDenied
    case insufficientPrivileges

    var errorDescription: String? {
        switch self {
        case .authenticationFailed:
            return "Failed to authenticate with Google. Please try again."
        case .networkUnavailable:
            return "No internet connection. Using cached events."
        // ... other cases
        }
    }
}
```

### Error Recovery Strategies

1. **Network Errors**: Exponential backoff + fallback to cache
2. **Auth Errors**: Auto-refresh token, fallback to re-authentication
3. **Data Errors**: Validate and skip corrupted entries
4. **System Errors**: Show user-friendly message + log for debugging

### Logging
```swift
enum LogLevel {
    case debug, info, warning, error, critical
}

class Logger {
    static func log(_ message: String, level: LogLevel = .info) {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        print("[\(timestamp)] [\(level)] \(message)")

        // In production: Send critical errors to crash reporting
        if level == .critical {
            // sendToCrashlytics(message)
        }
    }
}
```

---

## Performance Optimization

### 1. Lazy Loading
- Load events on-demand (7-day window)
- Pagination for large event lists
- Lazy view initialization in SwiftUI

### 2. Caching
- SwiftData for persistent cache
- In-memory cache for frequently accessed data
- HTTP response caching (URLSession)

### 3. Debouncing
- Debounce sync requests (avoid rapid successive calls)
- Throttle countdown timer updates (1 sec max)

### 4. Background Processing
- Sync in background threads
- Use background tasks for periodic sync
- Minimize main thread work

### 5. Memory Management
- Limit cached events (e.g., last 7 days + next 7 days)
- Clear old alerts after 24 hours
- Use weak references for delegates

---

## Testing Strategy

### 1. Unit Tests
- EventProcessor filtering logic
- MeetingLinkDetector pattern matching
- AlertManager scheduling algorithm
- Date/time calculations

### 2. Integration Tests
- Calendar API mocking
- SwiftData CRUD operations
- OAuth flow simulation
- Alert display workflow

### 3. UI Tests
- Alert window interaction
- Settings configuration
- Menu bar functionality

### 4. Performance Tests
- Sync performance with 1000+ events
- Alert display latency (<1 second)
- Memory usage under load

---

## Deployment Architecture

### Development Environment
```
Xcode 15+
macOS 13+ (Ventura)
Swift 5.9+
SwiftUI 4.0+
```

### Build Configurations

**Debug**:
- Verbose logging
- Mock API responses (optional)
- Relaxed code signing

**Release**:
- Optimizations enabled
- Minimal logging
- App Store distribution signing
- Hardened runtime enabled

### Distribution
- **Developer Testing**: Ad-hoc distribution
- **Beta Testing**: TestFlight
- **Production**: Mac App Store

---

## Scalability Considerations

### Current Design (MVP)
- Single Google account
- 7-day event window
- Polling-based sync (5 min)
- Local-only processing

### Future Scalability
- **Multiple Accounts**: Support 5+ Google accounts
- **Extended Window**: 30-day event window
- **Push Notifications**: Real-time updates via webhooks
- **Cloud Sync**: Cross-device alert state sync
- **Other Calendars**: Outlook, iCloud, Exchange

---

## Technology Stack Summary

| Layer | Technology | Purpose |
|-------|-----------|---------|
| **UI Framework** | SwiftUI 4.0+ | Declarative UI, native macOS design |
| **Window Management** | AppKit (NSWindow) | Full-screen overlay, menu bar |
| **Reactive Framework** | Combine | Data binding, event streams |
| **Concurrency** | Swift Concurrency (async/await) | Asynchronous operations |
| **Networking** | URLSession | HTTP requests to Google API |
| **Data Persistence** | SwiftData | Local event caching |
| **Secure Storage** | Keychain Services | OAuth token storage |
| **Authentication** | OAuth 2.0 (PKCE) | Google Calendar access |
| **API Integration** | Google Calendar API v3 | Event fetching |
| **Testing** | XCTest | Unit and integration tests |
| **UI Testing** | XCUITest | Automated UI testing |

---

## Next Steps

1. **Set up Xcode project** with proper structure
2. **Implement authentication** (OAuth 2.0 with Google)
3. **Build basic calendar sync** (fetch events)
4. **Create alert window UI** (full-screen overlay)
5. **Implement alert scheduling** (AlertManager)
6. **Add meeting link detection**
7. **Polish and test**

This architecture provides a solid foundation for building a reliable, performant, and maintainable calendar reminder application.
