# InYourFace App - Data Models

## Overview

This document provides comprehensive documentation of all data models used in the InYourFace application, including domain models, persistence models, API response models, and their relationships.

---

## Model Categories

1. **Domain Models**: Core business entities (events, alerts)
2. **Persistence Models**: SwiftData models for local storage
3. **API Models**: Google Calendar API response structures
4. **View Models**: Presentation layer state objects
5. **Configuration Models**: User settings and preferences

---

## 1. Domain Models

### CalendarEvent

The core event model representing a calendar event from any source.

```swift
import Foundation

/// Represents a calendar event with all associated metadata
struct CalendarEvent: Identifiable, Codable, Hashable {
    // MARK: - Identity
    let id: String  // Unique identifier from calendar provider
    let calendarId: String  // Which calendar this event belongs to

    // MARK: - Basic Information
    let title: String
    let description: String?
    let location: String?

    // MARK: - Timing
    let startTime: Date
    let endTime: Date
    let isAllDayEvent: Bool
    let timeZone: TimeZone

    // MARK: - Status
    let status: EventStatus  // confirmed, tentative, cancelled
    let attendanceStatus: AttendanceStatus  // accepted, declined, tentative, needsAction

    // MARK: - Meeting Information
    let meetingLink: MeetingLink?
    let attendees: [EventAttendee]
    let organizer: EventOrganizer?

    // MARK: - Metadata
    let createdAt: Date
    let updatedAt: Date
    let etag: String?  // For sync optimization
    let recurringEventId: String?  // If part of recurring series

    // MARK: - Computed Properties
    var isUpcoming: Bool {
        startTime > Date()
    }

    var isPast: Bool {
        endTime < Date()
    }

    var isHappening: Bool {
        let now = Date()
        return startTime <= now && endTime >= now
    }

    var duration: TimeInterval {
        endTime.timeIntervalSince(startTime)
    }

    var durationInMinutes: Int {
        Int(duration / 60)
    }

    var isDeclined: Bool {
        attendanceStatus == .declined
    }

    var shouldShowAlert: Bool {
        !isDeclined && !isPast && status != .cancelled
    }
}

/// Event status from calendar provider
enum EventStatus: String, Codable {
    case confirmed
    case tentative
    case cancelled
}

/// User's attendance status for the event
enum AttendanceStatus: String, Codable {
    case accepted
    case declined
    case tentative
    case needsAction
}
```

### MeetingLink

Represents a detected video conference link with platform information.

```swift
/// Video conference meeting link with platform detection
struct MeetingLink: Codable, Hashable {
    let url: URL
    let platform: VideoConferencePlatform
    let meetingId: String?
    let password: String?

    // MARK: - Computed Properties
    var displayName: String {
        platform.displayName
    }

    var iconName: String {
        platform.iconName
    }

    var canJoinDirectly: Bool {
        platform.supportsDeepLinking
    }

    // MARK: - Methods
    /// Opens the meeting link in the appropriate application
    func open() {
        if canJoinDirectly, let deepLink = platform.deepLink(for: url) {
            NSWorkspace.shared.open(deepLink)
        } else {
            NSWorkspace.shared.open(url)
        }
    }
}

/// Supported video conference platforms
enum VideoConferencePlatform: String, Codable, CaseIterable {
    // Popular platforms
    case googleMeet = "meet.google.com"
    case zoom = "zoom.us"
    case microsoftTeams = "teams.microsoft.com"
    case webex = "webex.com"
    case slack = "slack.com"

    // Other platforms
    case discord = "discord.gg"
    case whereby = "whereby.com"
    case around = "around.co"
    case jitsi = "meet.jit.si"
    case bluejeans = "bluejeans.com"
    case gotomeeting = "gotomeeting.com"
    case ringcentral = "meetings.ringcentral.com"
    case skype = "join.skype.com"
    case facetime = "facetime.apple.com"
    case chime = "chime.aws"
    case gather = "gather.town"
    case spatial = "spatial.chat"
    case unknown

    var displayName: String {
        switch self {
        case .googleMeet: return "Google Meet"
        case .zoom: return "Zoom"
        case .microsoftTeams: return "Microsoft Teams"
        case .webex: return "Webex"
        case .slack: return "Slack"
        case .discord: return "Discord"
        case .whereby: return "Whereby"
        case .around: return "Around"
        case .jitsi: return "Jitsi Meet"
        case .bluejeans: return "BlueJeans"
        case .gotomeeting: return "GoToMeeting"
        case .ringcentral: return "RingCentral"
        case .skype: return "Skype"
        case .facetime: return "FaceTime"
        case .chime: return "Amazon Chime"
        case .gather: return "Gather"
        case .spatial: return "Spatial Chat"
        case .unknown: return "Video Call"
        }
    }

    var iconName: String {
        // SF Symbol names or custom asset names
        switch self {
        case .googleMeet: return "video.fill"
        case .zoom: return "video.fill"
        case .microsoftTeams: return "video.fill"
        default: return "video"
        }
    }

    var supportsDeepLinking: Bool {
        switch self {
        case .zoom, .microsoftTeams, .slack, .discord:
            return true
        default:
            return false
        }
    }

    func deepLink(for url: URL) -> URL? {
        switch self {
        case .zoom:
            // Convert web URL to zoom:// deep link
            return URL(string: url.absoluteString.replacingOccurrences(of: "https://", with: "zoommtg://"))
        case .microsoftTeams:
            return URL(string: "msteams://" + url.absoluteString.replacingOccurrences(of: "https://teams.microsoft.com/", with: ""))
        case .slack:
            return URL(string: url.absoluteString.replacingOccurrences(of: "https://", with: "slack://"))
        default:
            return nil
        }
    }

    /// Detect platform from URL
    static func detect(from url: URL) -> VideoConferencePlatform {
        let host = url.host?.lowercased() ?? ""

        for platform in VideoConferencePlatform.allCases {
            if host.contains(platform.rawValue) {
                return platform
            }
        }

        return .unknown
    }
}
```

### EventAttendee

Represents an event attendee/participant.

```swift
struct EventAttendee: Codable, Hashable, Identifiable {
    let id: String  // Email address
    let email: String
    let displayName: String?
    let isOrganizer: Bool
    let responseStatus: AttendanceStatus
    let isOptional: Bool

    var name: String {
        displayName ?? email.components(separatedBy: "@").first ?? email
    }
}

struct EventOrganizer: Codable, Hashable {
    let email: String
    let displayName: String?

    var name: String {
        displayName ?? email
    }
}
```

### EventAlert

Represents a scheduled alert for a calendar event.

```swift
import Foundation

/// An alert scheduled to remind the user of an upcoming event
struct EventAlert: Identifiable, Codable {
    // MARK: - Identity
    let id: UUID
    let eventId: String

    // MARK: - Scheduling
    let event: CalendarEvent
    let scheduledTime: Date  // When to show the alert
    let leadTime: TimeInterval  // How many seconds before event

    // MARK: - State
    var dismissed: Bool = false
    var shown: Bool = false
    var snoozedUntil: Date?
    var snoozeCount: Int = 0
    var shownAt: Date?

    // MARK: - Computed Properties
    var isDue: Bool {
        if let snoozedUntil = snoozedUntil {
            return Date() >= snoozedUntil
        }
        return Date() >= scheduledTime && !dismissed
    }

    var isSnoozed: Bool {
        guard let snoozedUntil = snoozedUntil else { return false }
        return Date() < snoozedUntil
    }

    var isActive: Bool {
        !dismissed && event.isUpcoming
    }

    var remainingTime: TimeInterval {
        event.startTime.timeIntervalSince(Date())
    }

    var remainingTimeFormatted: String {
        let seconds = Int(remainingTime)

        if seconds < 0 {
            return "Event started"
        } else if seconds < 60 {
            return "\(seconds) second\(seconds == 1 ? "" : "s")"
        } else if seconds < 3600 {
            let minutes = seconds / 60
            return "\(minutes) minute\(minutes == 1 ? "" : "s")"
        } else {
            let hours = seconds / 3600
            let minutes = (seconds % 3600) / 60
            if minutes == 0 {
                return "\(hours) hour\(hours == 1 ? "" : "s")"
            }
            return "\(hours)h \(minutes)m"
        }
    }

    // MARK: - Methods
    mutating func snooze(for duration: TimeInterval) {
        snoozedUntil = Date().addingTimeInterval(duration)
        snoozeCount += 1
    }

    mutating func snoozeUntilEvent() {
        // Snooze until 1 minute before event
        snoozedUntil = event.startTime.addingTimeInterval(-60)
        snoozeCount += 1
    }

    mutating func dismiss() {
        dismissed = true
    }

    mutating func markShown() {
        shown = true
        shownAt = Date()
    }
}
```

---

## 2. Persistence Models (SwiftData)

### CachedCalendarEvent

SwiftData model for persisting calendar events locally.

```swift
import SwiftData
import Foundation

@Model
final class CachedCalendarEvent {
    // MARK: - Identity
    @Attribute(.unique) var id: String
    var calendarId: String

    // MARK: - Basic Information
    var title: String
    var eventDescription: String?
    var location: String?

    // MARK: - Timing
    var startTime: Date
    var endTime: Date
    var isAllDayEvent: Bool
    var timeZoneIdentifier: String

    // MARK: - Status
    var status: String  // EventStatus.rawValue
    var attendanceStatus: String  // AttendanceStatus.rawValue

    // MARK: - Meeting Information
    var meetingLinkURL: String?
    var meetingPlatform: String?
    var meetingId: String?
    var meetingPassword: String?

    // MARK: - Attendees (JSON encoded)
    var attendeesData: Data?
    var organizerEmail: String?
    var organizerDisplayName: String?

    // MARK: - Metadata
    var createdAt: Date
    var updatedAt: Date
    var etag: String?
    var recurringEventId: String?
    var lastSyncedAt: Date

    // MARK: - Relationships
    @Relationship(deleteRule: .cascade, inverse: \CachedEventAlert.cachedEvent)
    var alerts: [CachedEventAlert]?

    // MARK: - Computed Properties
    var timeZone: TimeZone {
        TimeZone(identifier: timeZoneIdentifier) ?? .current
    }

    var attendees: [EventAttendee] {
        guard let attendeesData = attendeesData else { return [] }
        return (try? JSONDecoder().decode([EventAttendee].self, from: attendeesData)) ?? []
    }

    // MARK: - Initialization
    init(from event: CalendarEvent) {
        self.id = event.id
        self.calendarId = event.calendarId
        self.title = event.title
        self.eventDescription = event.description
        self.location = event.location
        self.startTime = event.startTime
        self.endTime = event.endTime
        self.isAllDayEvent = event.isAllDayEvent
        self.timeZoneIdentifier = event.timeZone.identifier
        self.status = event.status.rawValue
        self.attendanceStatus = event.attendanceStatus.rawValue
        self.meetingLinkURL = event.meetingLink?.url.absoluteString
        self.meetingPlatform = event.meetingLink?.platform.rawValue
        self.meetingId = event.meetingLink?.meetingId
        self.meetingPassword = event.meetingLink?.password
        self.attendeesData = try? JSONEncoder().encode(event.attendees)
        self.organizerEmail = event.organizer?.email
        self.organizerDisplayName = event.organizer?.displayName
        self.createdAt = event.createdAt
        self.updatedAt = event.updatedAt
        self.etag = event.etag
        self.recurringEventId = event.recurringEventId
        self.lastSyncedAt = Date()
    }

    // MARK: - Conversion
    func toDomainModel() -> CalendarEvent {
        let meetingLink: MeetingLink? = {
            guard let urlString = meetingLinkURL,
                  let url = URL(string: urlString),
                  let platformString = meetingPlatform,
                  let platform = VideoConferencePlatform(rawValue: platformString) else {
                return nil
            }
            return MeetingLink(
                url: url,
                platform: platform,
                meetingId: meetingId,
                password: meetingPassword
            )
        }()

        let organizer: EventOrganizer? = {
            guard let email = organizerEmail else { return nil }
            return EventOrganizer(email: email, displayName: organizerDisplayName)
        }()

        return CalendarEvent(
            id: id,
            calendarId: calendarId,
            title: title,
            description: eventDescription,
            location: location,
            startTime: startTime,
            endTime: endTime,
            isAllDayEvent: isAllDayEvent,
            timeZone: timeZone,
            status: EventStatus(rawValue: status) ?? .confirmed,
            attendanceStatus: AttendanceStatus(rawValue: attendanceStatus) ?? .needsAction,
            meetingLink: meetingLink,
            attendees: attendees,
            organizer: organizer,
            createdAt: createdAt,
            updatedAt: updatedAt,
            etag: etag,
            recurringEventId: recurringEventId
        )
    }
}
```

### CachedEventAlert

SwiftData model for persisting alerts.

```swift
import SwiftData
import Foundation

@Model
final class CachedEventAlert {
    // MARK: - Identity
    @Attribute(.unique) var id: UUID
    var eventId: String

    // MARK: - Scheduling
    var scheduledTime: Date
    var leadTime: TimeInterval

    // MARK: - State
    var dismissed: Bool
    var shown: Bool
    var snoozedUntil: Date?
    var snoozeCount: Int
    var shownAt: Date?

    // MARK: - Relationships
    var cachedEvent: CachedCalendarEvent?

    // MARK: - Initialization
    init(from alert: EventAlert) {
        self.id = alert.id
        self.eventId = alert.eventId
        self.scheduledTime = alert.scheduledTime
        self.leadTime = alert.leadTime
        self.dismissed = alert.dismissed
        self.shown = alert.shown
        self.snoozedUntil = alert.snoozedUntil
        self.snoozeCount = alert.snoozeCount
        self.shownAt = alert.shownAt
    }

    // MARK: - Conversion
    func toDomainModel(event: CalendarEvent) -> EventAlert {
        EventAlert(
            id: id,
            eventId: eventId,
            event: event,
            scheduledTime: scheduledTime,
            leadTime: leadTime,
            dismissed: dismissed,
            shown: shown,
            snoozedUntil: snoozedUntil,
            snoozeCount: snoozeCount,
            shownAt: shownAt
        )
    }
}
```

### AppConfiguration

SwiftData model for app settings and preferences.

```swift
import SwiftData
import Foundation

@Model
final class AppConfiguration {
    // MARK: - Alert Settings
    var defaultLeadTime: TimeInterval  // Default: 60 seconds (1 minute)
    var customLeadTimes: Data?  // [String: TimeInterval] encoded

    // MARK: - Calendar Filters
    var enabledCalendarIds: [String]
    var filterDeclinedEvents: Bool
    var filterAllDayEvents: Bool
    var filterKeywords: [String]  // Events containing these keywords

    // MARK: - Sync Settings
    var syncInterval: TimeInterval  // Default: 300 seconds (5 minutes)
    var enablePushNotifications: Bool
    var lastSyncTime: Date?

    // MARK: - UI Preferences
    var theme: String  // "system", "light", "dark"
    var customSoundEnabled: Bool
    var customSoundPath: String?
    var alertWindowSize: String  // "fullscreen", "large", "medium"

    // MARK: - Advanced
    var enableDebugLogging: Bool
    var maxCachedEvents: Int  // Default: 1000
    var eventRetentionDays: Int  // Default: 7 days

    // MARK: - Initialization
    init() {
        self.defaultLeadTime = 60
        self.enabledCalendarIds = []
        self.filterDeclinedEvents = true
        self.filterAllDayEvents = false
        self.filterKeywords = []
        self.syncInterval = 300
        self.enablePushNotifications = false
        self.theme = "system"
        self.customSoundEnabled = false
        self.alertWindowSize = "fullscreen"
        self.enableDebugLogging = false
        self.maxCachedEvents = 1000
        self.eventRetentionDays = 7
    }

    // MARK: - Custom Lead Times
    func getLeadTime(for calendarId: String) -> TimeInterval {
        guard let data = customLeadTimes,
              let leadTimes = try? JSONDecoder().decode([String: TimeInterval].self, from: data) else {
            return defaultLeadTime
        }
        return leadTimes[calendarId] ?? defaultLeadTime
    }

    func setLeadTime(_ time: TimeInterval, for calendarId: String) {
        var leadTimes = (try? JSONDecoder().decode([String: TimeInterval].self, from: customLeadTimes ?? Data())) ?? [:]
        leadTimes[calendarId] = time
        customLeadTimes = try? JSONEncoder().encode(leadTimes)
    }
}
```

---

## 3. API Models (Google Calendar)

### GoogleCalendarEvent

Response model from Google Calendar API.

```swift
/// Google Calendar API Event response
/// https://developers.google.com/calendar/api/v3/reference/events
struct GoogleCalendarEvent: Codable {
    let id: String
    let status: String?  // "confirmed", "tentative", "cancelled"
    let summary: String?
    let description: String?
    let location: String?

    // Timing
    let start: GoogleEventDateTime
    let end: GoogleEventDateTime
    let timeZone: String?

    // Attendees
    let attendees: [GoogleAttendee]?
    let organizer: GoogleOrganizer?

    // Meeting data
    let conferenceData: GoogleConferenceData?
    let hangoutLink: String?

    // Metadata
    let created: String?  // RFC3339 timestamp
    let updated: String?  // RFC3339 timestamp
    let etag: String?
    let recurringEventId: String?

    // Convert to domain model
    func toDomainModel(calendarId: String, userEmail: String) -> CalendarEvent {
        // Parse dates
        let startDate = start.dateTime ?? start.date ?? Date()
        let endDate = end.dateTime ?? end.date ?? Date()

        // Determine attendance status
        let attendanceStatus: AttendanceStatus = {
            guard let attendees = attendees else { return .needsAction }
            let userAttendee = attendees.first { $0.email?.lowercased() == userEmail.lowercased() }
            return userAttendee?.responseStatus ?? .needsAction
        }()

        // Extract meeting link
        let meetingLink: MeetingLink? = extractMeetingLink()

        // Parse organizer
        let eventOrganizer: EventOrganizer? = {
            guard let org = organizer else { return nil }
            return EventOrganizer(email: org.email, displayName: org.displayName)
        }()

        // Convert attendees
        let eventAttendees: [EventAttendee] = (attendees ?? []).compactMap { attendee in
            guard let email = attendee.email else { return nil }
            return EventAttendee(
                id: email,
                email: email,
                displayName: attendee.displayName,
                isOrganizer: attendee.organizer ?? false,
                responseStatus: attendee.responseStatus ?? .needsAction,
                isOptional: attendee.optional ?? false
            )
        }

        return CalendarEvent(
            id: id,
            calendarId: calendarId,
            title: summary ?? "(No title)",
            description: description,
            location: location,
            startTime: startDate,
            endTime: endDate,
            isAllDayEvent: start.date != nil,
            timeZone: TimeZone(identifier: timeZone ?? "UTC") ?? .current,
            status: EventStatus(rawValue: status ?? "confirmed") ?? .confirmed,
            attendanceStatus: attendanceStatus,
            meetingLink: meetingLink,
            attendees: eventAttendees,
            organizer: eventOrganizer,
            createdAt: ISO8601DateFormatter().date(from: created ?? "") ?? Date(),
            updatedAt: ISO8601DateFormatter().date(from: updated ?? "") ?? Date(),
            etag: etag,
            recurringEventId: recurringEventId
        )
    }

    private func extractMeetingLink() -> MeetingLink? {
        // Priority 1: conferenceData
        if let conferenceData = conferenceData,
           let entryPoint = conferenceData.entryPoints?.first(where: { $0.entryPointType == "video" }),
           let url = URL(string: entryPoint.uri) {
            let platform = VideoConferencePlatform.detect(from: url)
            return MeetingLink(url: url, platform: platform, meetingId: nil, password: nil)
        }

        // Priority 2: hangoutLink (Google Meet)
        if let hangoutLink = hangoutLink,
           let url = URL(string: hangoutLink) {
            return MeetingLink(url: url, platform: .googleMeet, meetingId: nil, password: nil)
        }

        // Priority 3: Parse description for URLs
        if let description = description {
            return MeetingLinkDetector.extract(from: description)
        }

        return nil
    }
}

struct GoogleEventDateTime: Codable {
    let date: Date?  // For all-day events (YYYY-MM-DD)
    let dateTime: Date?  // For timed events (RFC3339)
    let timeZone: String?

    enum CodingKeys: String, CodingKey {
        case date
        case dateTime
        case timeZone
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        // Parse date string (all-day)
        if let dateString = try? container.decode(String.self, forKey: .date) {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            self.date = formatter.date(from: dateString)
        } else {
            self.date = nil
        }

        // Parse dateTime (RFC3339)
        if let dateTimeString = try? container.decode(String.self, forKey: .dateTime) {
            self.dateTime = ISO8601DateFormatter().date(from: dateTimeString)
        } else {
            self.dateTime = nil
        }

        self.timeZone = try? container.decode(String.self, forKey: .timeZone)
    }
}

struct GoogleAttendee: Codable {
    let email: String?
    let displayName: String?
    let organizer: Bool?
    let optional: Bool?
    let responseStatus: AttendanceStatus?

    enum CodingKeys: String, CodingKey {
        case email
        case displayName
        case organizer
        case optional
        case responseStatus
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        email = try? container.decode(String.self, forKey: .email)
        displayName = try? container.decode(String.self, forKey: .displayName)
        organizer = try? container.decode(Bool.self, forKey: .organizer)
        optional = try? container.decode(Bool.self, forKey: .optional)

        if let statusString = try? container.decode(String.self, forKey: .responseStatus) {
            responseStatus = AttendanceStatus(rawValue: statusString)
        } else {
            responseStatus = nil
        }
    }
}

struct GoogleOrganizer: Codable {
    let email: String
    let displayName: String?
}

struct GoogleConferenceData: Codable {
    let entryPoints: [GoogleEntryPoint]?
    let conferenceSolution: GoogleConferenceSolution?
}

struct GoogleEntryPoint: Codable {
    let entryPointType: String  // "video", "phone", "sip", "more"
    let uri: String
    let label: String?
    let meetingCode: String?
    let password: String?
}

struct GoogleConferenceSolution: Codable {
    let name: String  // e.g., "Google Meet"
    let iconUri: String?
}
```

### GoogleCalendarListResponse

Response from listing calendars.

```swift
struct GoogleCalendarListResponse: Codable {
    let items: [GoogleCalendar]
    let nextPageToken: String?
}

struct GoogleCalendar: Codable, Identifiable {
    let id: String
    let summary: String  // Calendar name
    let description: String?
    let primary: Bool?
    let accessRole: String  // "owner", "writer", "reader"
    let backgroundColor: String?
    let foregroundColor: String?
    let selected: Bool?

    var isEditable: Bool {
        accessRole == "owner" || accessRole == "writer"
    }
}
```

### GoogleEventsListResponse

Response from listing events.

```swift
struct GoogleEventsListResponse: Codable {
    let items: [GoogleCalendarEvent]
    let nextPageToken: String?
    let nextSyncToken: String?
}
```

---

## 4. View Models

### AlertViewModel

View model for the alert window.

```swift
import SwiftUI
import Combine

@MainActor
class AlertViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var alert: EventAlert?
    @Published var remainingTime: TimeInterval = 0
    @Published var isVisible: Bool = false

    // MARK: - Private Properties
    private var countdownTimer: Timer?
    private let alertManager: AlertManager

    // MARK: - Computed Properties
    var eventTitle: String {
        alert?.event.title ?? ""
    }

    var eventTime: String {
        guard let alert = alert else { return "" }
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return "\(formatter.string(from: alert.event.startTime)) - \(formatter.string(from: alert.event.endTime))"
    }

    var countdownText: String {
        alert?.remainingTimeFormatted ?? ""
    }

    var hasM eetingLink: Bool {
        alert?.event.meetingLink != nil
    }

    var meetingLinkPlatform: String {
        alert?.event.meetingLink?.displayName ?? ""
    }

    // MARK: - Initialization
    init(alertManager: AlertManager) {
        self.alertManager = alertManager
    }

    // MARK: - Methods
    func show(_ alert: EventAlert) {
        self.alert = alert
        self.isVisible = true
        startCountdown()
    }

    func dismiss() {
        alertManager.dismissAlert()
        stopCountdown()
        self.alert = nil
        self.isVisible = false
    }

    func snooze(_ duration: TimeInterval) {
        alertManager.snoozeAlert(duration: duration)
        dismiss()
    }

    func joinMeeting() {
        alert?.event.meetingLink?.open()
        dismiss()
    }

    private func startCountdown() {
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateCountdown()
        }
    }

    private func stopCountdown() {
        countdownTimer?.invalidate()
        countdownTimer = nil
    }

    private func updateCountdown() {
        guard let alert = alert else { return }
        remainingTime = alert.remainingTime

        // Auto-dismiss if event has started
        if remainingTime < -300 {  // 5 minutes after start
            dismiss()
        }
    }
}
```

### SettingsViewModel

View model for settings/preferences.

```swift
import SwiftUI

@MainActor
class SettingsViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var defaultLeadTime: TimeInterval = 60
    @Published var enabledCalendars: Set<String> = []
    @Published var filterDeclinedEvents: Bool = true
    @Published var theme: AppTheme = .system
    @Published var calendars: [GoogleCalendar] = []

    // MARK: - Dependencies
    private let settingsRepository: SettingsRepository
    private let calendarService: CalendarSyncService

    // MARK: - Initialization
    init(settingsRepository: SettingsRepository, calendarService: CalendarSyncService) {
        self.settingsRepository = settingsRepository
        self.calendarService = calendarService
        loadSettings()
    }

    // MARK: - Methods
    func loadSettings() {
        let config = settingsRepository.loadConfiguration()
        defaultLeadTime = config.defaultLeadTime
        enabledCalendars = Set(config.enabledCalendarIds)
        filterDeclinedEvents = config.filterDeclinedEvents
        theme = AppTheme(rawValue: config.theme) ?? .system
    }

    func saveSettings() {
        var config = settingsRepository.loadConfiguration()
        config.defaultLeadTime = defaultLeadTime
        config.enabledCalendarIds = Array(enabledCalendars)
        config.filterDeclinedEvents = filterDeclinedEvents
        config.theme = theme.rawValue
        settingsRepository.saveConfiguration(config)
    }

    func loadCalendars() async {
        do {
            calendars = try await calendarService.fetchCalendars()
        } catch {
            print("Error loading calendars: \(error)")
        }
    }

    func toggleCalendar(_ calendarId: String) {
        if enabledCalendars.contains(calendarId) {
            enabledCalendars.remove(calendarId)
        } else {
            enabledCalendars.insert(calendarId)
        }
        saveSettings()
    }
}

enum AppTheme: String, CaseIterable {
    case system
    case light
    case dark

    var displayName: String {
        rawValue.capitalized
    }
}
```

---

## 5. Utility Models

### SnoozeOption

Predefined snooze durations.

```swift
enum SnoozeOption: CaseIterable {
    case oneMinute
    case fiveMinutes
    case untilEvent
    case custom(TimeInterval)

    var displayName: String {
        switch self {
        case .oneMinute: return "1 minute"
        case .fiveMinutes: return "5 minutes"
        case .untilEvent: return "Until Event"
        case .custom(let interval):
            let minutes = Int(interval / 60)
            return "\(minutes) minutes"
        }
    }

    var duration: TimeInterval? {
        switch self {
        case .oneMinute: return 60
        case .fiveMinutes: return 300
        case .untilEvent: return nil  // Special handling
        case .custom(let interval): return interval
        }
    }

    static var allCases: [SnoozeOption] {
        [.oneMinute, .fiveMinutes, .untilEvent]
    }
}
```

### SyncState

Represents the current sync state.

```swift
enum SyncState: Equatable {
    case idle
    case syncing
    case success(eventCount: Int, timestamp: Date)
    case failure(error: String)

    var displayMessage: String {
        switch self {
        case .idle: return "Ready to sync"
        case .syncing: return "Syncing..."
        case .success(let count, let date):
            let formatter = DateFormatter()
            formatter.timeStyle = .short
            return "Synced \(count) events at \(formatter.string(from: date))"
        case .failure(let error): return "Sync failed: \(error)"
        }
    }
}
```

---

## Model Relationships Diagram

```
CalendarEvent
    ├── id (String)
    ├── calendarId (String)
    ├── meetingLink? (MeetingLink)
    │       ├── url (URL)
    │       ├── platform (VideoConferencePlatform)
    │       └── meetingId? (String)
    ├── attendees ([EventAttendee])
    │       ├── email (String)
    │       └── responseStatus (AttendanceStatus)
    └── organizer? (EventOrganizer)

EventAlert
    ├── id (UUID)
    ├── eventId (String) → CalendarEvent.id
    ├── event (CalendarEvent) [embedded]
    └── scheduledTime (Date)

CachedCalendarEvent (SwiftData)
    ├── id (String) [@Attribute(.unique)]
    └── alerts ([CachedEventAlert]) [@Relationship]

CachedEventAlert (SwiftData)
    ├── id (UUID) [@Attribute(.unique)]
    ├── eventId (String)
    └── cachedEvent (CachedCalendarEvent) [@Relationship inverse]

AppConfiguration (SwiftData)
    ├── Singleton model
    └── Global app settings
```

---

## Data Flow

### 1. Event Sync Flow
```
Google Calendar API
    ↓ (GoogleCalendarEvent)
EventMapper.toDomainModel()
    ↓ (CalendarEvent)
LocalCache.save()
    ↓ (CachedCalendarEvent)
SwiftData Persistent Store
```

### 2. Alert Creation Flow
```
CalendarEvent
    ↓
AlertManager.scheduleAlert()
    ↓ (EventAlert)
LocalCache.save()
    ↓ (CachedEventAlert)
SwiftData Persistent Store
```

### 3. Alert Display Flow
```
CachedEventAlert (from SwiftData)
    ↓
AlertRepository.toDomainModel()
    ↓ (EventAlert)
AlertViewModel.show()
    ↓
AlertWindow (SwiftUI View)
```

---

## Best Practices

### 1. Immutability
- Domain models (CalendarEvent, EventAlert) are structs (value types)
- Use `mutating` functions for state changes
- SwiftData models are classes (required by framework)

### 2. Type Safety
- Use enums for fixed sets of values (EventStatus, VideoConferencePlatform)
- Use strong types instead of strings (TimeInterval, URL)
- Leverage Swift's type system for compile-time safety

### 3. Separation of Concerns
- Domain models: Pure business logic
- Persistence models: SwiftData-specific
- API models: Mirror API structure
- View models: UI state and presentation logic

### 4. Error Handling
- All API calls return `Result<T, Error>` or use `throws`
- Validate data before creating models
- Gracefully handle missing/null fields

### 5. Performance
- Use lazy loading for large collections
- Index frequently queried fields (SwiftData)
- Cache computed properties when expensive

---

## Summary

This data model architecture provides:

- ✅ Clear separation between domain, persistence, and presentation
- ✅ Type-safe models with compile-time guarantees
- ✅ SwiftData integration for modern persistence
- ✅ Easy mapping between API and domain models
- ✅ Testable structures (no framework dependencies in domain)
- ✅ Scalable design for future features

All models are designed to be:
- **Immutable** where possible
- **Codable** for serialization
- **Hashable/Equatable** for comparisons
- **Identifiable** for SwiftUI
