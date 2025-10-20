# In Your Face - macOS Calendar Reminder App

## Project Overview
A macOS native app that displays unmissable, full-screen alerts for upcoming calendar events, with Google Calendar integration. Designed to help users with focus issues, ADHD, or time blindness never miss a meeting.

## Core Problem
Users who get deeply focused on work often miss standard calendar notifications. This app solves this by creating unavoidable, full-screen reminders that block the view until acknowledged.

---

## Key Features

### Phase 1 - MVP (Core Functionality)
1. **Google Calendar Integration**
   - OAuth 2.0 authentication with Google
   - Read-only access to calendar events
   - Sync calendar events in real-time or polling intervals
   - Support for multiple Google accounts

2. **Full-Screen Alert System**
   - Borderless, full-screen window that overlays all other applications
   - Display event details:
     - Event title
     - Start and end time
     - Countdown timer to event start
   - Always-on-top window priority
   - Blur/dim background desktop

3. **Alert Timing**
   - Configurable lead time (e.g., 1 min, 5 min, 10 min before event)
   - Smart timing based on event type

4. **Basic Actions**
   - "OK" button to dismiss alert
   - Snooze options:
     - 1 minute
     - 5 minutes
     - Until event starts
   - Custom snooze time

### Phase 2 - Enhanced Features
1. **Video Conference Detection**
   - Automatically detect meeting links in event descriptions
   - Support for common platforms:
     - Google Meet
     - Zoom
     - Microsoft Teams
     - Webex
     - Slack Huddles
   - "Join" button to open meeting link directly

2. **Event Filtering**
   - Filter which calendars to monitor
   - Filter by event types (meetings vs. all-day events)
   - Ignore declined events
   - Keyword-based filters

3. **Customization**
   - Custom alert sounds
   - Theme options (light/dark)
   - Alert window size options
   - Custom countdown formats

### Phase 3 - Advanced Features
1. **Menu Bar Integration**
   - Menu bar app with upcoming events
   - Quick settings access
   - Pause notifications temporarily

2. **Smart Features**
   - Do Not Disturb integration
   - Focus mode detection
   - Travel time calculation for in-person meetings
   - Recurring event intelligence

3. **Analytics & Insights**
   - Meeting attendance tracking
   - Snooze patterns
   - Most missed meeting types

---

## Technical Architecture

### Technology Stack

#### Core Framework
- **Swift** - Native macOS development
- **SwiftUI** - Modern UI framework for macOS 12+
- **AppKit** - For window management and system-level controls

#### Google Calendar Integration
- **Google Calendar API v3**
- **OAuth 2.0** - Google Sign-In SDK for macOS
- **URLSession** - API communication
- **Combine** - Reactive data flow

#### Data & Storage
- **SwiftData** or **Core Data** - Local event caching
- **Keychain** - Secure OAuth token storage
- **UserDefaults** - User preferences

#### Background Processing
- **NSBackgroundActivityScheduler** - Periodic calendar sync
- **Timer** - Countdown and alert scheduling
- **NotificationCenter** - Event coordination

### System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     User Interface Layer                     │
│  - Full-Screen Alert Window (SwiftUI)                       │
│  - Menu Bar App (AppKit)                                     │
│  - Settings/Preferences Panel                                │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                    Business Logic Layer                      │
│  - AlertManager: Schedules and displays alerts               │
│  - EventProcessor: Filters and processes calendar events     │
│  - MeetingLinkDetector: Extracts video conference URLs       │
│  - SnoozeManager: Handles snooze logic                       │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                      Data Layer                              │
│  - CalendarSyncService: Syncs with Google Calendar           │
│  - LocalCache: Stores events locally (SwiftData)             │
│  - AuthenticationManager: Handles OAuth flow                 │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                    External Services                         │
│  - Google Calendar API                                       │
│  - Google OAuth 2.0                                          │
└─────────────────────────────────────────────────────────────┘
```

### Key Components

#### 1. AlertManager
```swift
class AlertManager {
    func scheduleAlert(for event: CalendarEvent, leadTime: TimeInterval)
    func showAlert(_ alert: EventAlert)
    func dismissAlert()
    func snoozeAlert(_ duration: TimeInterval)
}
```

#### 2. CalendarSyncService
```swift
class CalendarSyncService {
    func authenticate() async throws
    func fetchEvents(from: Date, to: Date) async throws -> [CalendarEvent]
    func startPeriodicSync(interval: TimeInterval)
}
```

#### 3. EventProcessor
```swift
class EventProcessor {
    func filterEvents(_ events: [CalendarEvent]) -> [CalendarEvent]
    func extractMeetingLink(from event: CalendarEvent) -> URL?
    func shouldShowAlert(for event: CalendarEvent) -> Bool
}
```

---

## Development Phases

### Phase 1: Foundation (Week 1-2)
- [ ] Set up Xcode project with SwiftUI + AppKit
- [ ] Implement Google OAuth 2.0 authentication flow
- [ ] Create basic Google Calendar API integration
- [ ] Build local data models (Event, Alert, etc.)
- [ ] Implement local caching with SwiftData

### Phase 2: Core Alert System (Week 2-3)
- [ ] Create full-screen window overlay
- [ ] Design and implement alert UI based on screenshot
- [ ] Build countdown timer functionality
- [ ] Implement OK and dismiss actions
- [ ] Add snooze functionality with presets

### Phase 3: Calendar Sync & Scheduling (Week 3-4)
- [ ] Background calendar synchronization
- [ ] Alert scheduling system
- [ ] Event filtering logic
- [ ] Handle multiple events and alert queuing

### Phase 4: Meeting Link Detection (Week 4-5)
- [ ] URL extraction from event descriptions
- [ ] Platform detection (Zoom, Meet, Teams, etc.)
- [ ] Join button implementation
- [ ] Deep linking to video apps

### Phase 5: Polish & Settings (Week 5-6)
- [ ] Settings/Preferences panel
- [ ] Customization options (themes, sounds, timing)
- [ ] Menu bar app integration
- [ ] Onboarding flow
- [ ] Error handling and edge cases

### Phase 6: Testing & Release (Week 6-7)
- [ ] Unit tests for core logic
- [ ] UI tests for alert flow
- [ ] Beta testing with real users
- [ ] App Store preparation (icons, screenshots, description)
- [ ] Privacy policy and terms of service

---

## Google Calendar Integration Details

### OAuth 2.0 Setup
1. Create project in Google Cloud Console
2. Enable Google Calendar API
3. Configure OAuth consent screen
4. Create OAuth 2.0 credentials (Desktop app)
5. Download client configuration

### Required Scopes
```
https://www.googleapis.com/auth/calendar.readonly
https://www.googleapis.com/auth/calendar.events.readonly
```

### API Endpoints
- **List Events**: `GET /calendar/v3/calendars/{calendarId}/events`
- **Watch Events**: `POST /calendar/v3/calendars/{calendarId}/events/watch` (for real-time updates)

### Sync Strategy
- **Initial Sync**: Fetch events for next 7 days
- **Incremental Sync**: Poll every 5-15 minutes
- **Push Notifications**: Use Calendar API push notifications for real-time updates (advanced)

---

## UI/UX Design

### Alert Window Design (Based on Screenshot)
```
┌─────────────────────────────────────────────────────────┐
│                                                         │
│                    [Alarm Icon]                         │
│                                                         │
│              │ Design Review                            │
│              9:00 AM - 10:00 AM                         │
│                                                         │
│          The event will start in 58 seconds             │
│                                                         │
│                                                         │
│               [Chat Icon] [Calendar Icon]               │
│                                                         │
│          ┌─────────────────────────────┐               │
│          │     [Video] Join      [▼]   │               │
│          └─────────────────────────────┘               │
│          ┌─────────────────────────────┐               │
│          │           OK                │               │
│          └─────────────────────────────┘               │
│                                                         │
│                    Snooze                               │
│     [1 minute] [5 minutes] [Until Event] [⊙]          │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

### Design Specifications
- **Window**: Borderless, full-screen overlay with blur background
- **Typography**:
  - Title: Large, bold (SF Pro Display, 32pt)
  - Time: Medium (SF Pro, 20pt)
  - Countdown: Regular (SF Pro, 16pt)
- **Colors**:
  - Primary action (Join): Orange (#FF9500)
  - Secondary action (OK): Dark gray
  - Background: Semi-transparent dark with blur
- **Spacing**: Generous padding for readability
- **Icons**: SF Symbols for consistency

---

## macOS Permissions & Requirements

### Required Permissions
1. **Accessibility Access** - For full-screen window overlay
2. **Internet Access** - For Google Calendar API
3. **Keychain Access** - For storing OAuth tokens

### System Requirements
- macOS 12.0+ (Monterey or later)
- Internet connection
- Google account

### App Sandbox Considerations
- Network client entitlement
- Keychain access entitlement
- May need to disable sandbox for full-screen overlay (investigate)

---

## Data Models

### CalendarEvent
```swift
struct CalendarEvent: Identifiable, Codable {
    let id: String
    let title: String
    let startTime: Date
    let endTime: Date
    let description: String?
    let location: String?
    let meetingLink: URL?
    let attendees: [String]
    let calendarId: String
    let status: EventStatus
}
```

### EventAlert
```swift
struct EventAlert: Identifiable {
    let id: UUID
    let event: CalendarEvent
    let scheduledTime: Date
    let leadTime: TimeInterval
    var snoozedUntil: Date?
    var dismissed: Bool
}
```

### AppSettings
```swift
struct AppSettings: Codable {
    var defaultLeadTime: TimeInterval = 60 // 1 minute
    var enabledCalendars: [String] = []
    var filterDeclinedEvents: Bool = true
    var theme: Theme = .system
    var customSoundEnabled: Bool = false
    var customSoundPath: String?
}
```

---

## Security & Privacy

### Data Handling
- OAuth tokens stored securely in Keychain
- Calendar data cached locally, encrypted at rest
- No data sent to third-party servers
- All processing happens on-device

### Privacy Policy Requirements
- Disclose Google Calendar data access
- Explain local data storage
- Describe OAuth token usage
- User data deletion process

---

## Future Enhancements

### v2.0 Features
- Support for other calendar services (Outlook, iCloud, etc.)
- Natural language event creation
- Meeting preparation checklist
- Integration with task management apps
- Apple Watch companion app
- iOS version with cross-device sync

### Advanced Features
- AI-powered meeting summaries
- Automatic meeting notes
- Smart scheduling suggestions
- Focus mode integration with macOS
- Calendar analytics and insights

---

## Success Metrics

### MVP Success Criteria
- Users can authenticate with Google Calendar
- Events sync reliably within 5 minutes
- Alerts appear full-screen at specified time
- Users can dismiss or snooze alerts
- Meeting links are detected and joinable
- App runs stably without crashes

### User Experience Goals
- Alert appears within 1 second of scheduled time
- Sync completes in < 10 seconds
- Zero missed alerts for active events
- < 2% crash rate
- 4.5+ App Store rating

---

## Resources & References

### Documentation
- [Google Calendar API Documentation](https://developers.google.com/calendar/api/guides/overview)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [AppKit Window Management](https://developer.apple.com/documentation/appkit/windows_panels_and_screens)

### Similar Apps (for inspiration)
- In Your Face (inyourface.app)
- Meeter
- Next Meeting
- Fantastical

### Design Resources
- [macOS Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/macos)
- SF Symbols app for icons
- [macOS Big Sur Design Kit](https://developer.apple.com/design/resources/)

---

## Next Steps

1. **Set up development environment**
   - Install Xcode 15+
   - Create Apple Developer account (for distribution)
   - Set up Google Cloud Console project

2. **Create basic project structure**
   - Initialize Xcode project
   - Set up SwiftUI + AppKit hybrid structure
   - Configure build settings and entitlements

3. **Start with authentication**
   - Implement Google OAuth flow
   - Test token storage and refresh
   - Build simple calendar list view

4. **Build MVP iteratively**
   - Focus on one feature at a time
   - Test thoroughly before moving to next phase
   - Gather user feedback early and often
