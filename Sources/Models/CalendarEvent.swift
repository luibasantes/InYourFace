import Foundation

/// Represents a calendar event with all associated metadata
struct CalendarEvent: Identifiable, Codable, Hashable {
    // MARK: - Identity
    let id: String
    let calendarId: String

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
    let status: EventStatus
    let attendanceStatus: AttendanceStatus

    // MARK: - Meeting Information
    let meetingLink: MeetingLink?
    let attendees: [EventAttendee]
    let organizer: EventOrganizer?

    // MARK: - Metadata
    let createdAt: Date
    let updatedAt: Date
    let etag: String?
    let recurringEventId: String?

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

/// Event attendee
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

/// Event organizer
struct EventOrganizer: Codable, Hashable {
    let email: String
    let displayName: String?

    var name: String {
        displayName ?? email
    }
}
