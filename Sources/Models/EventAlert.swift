import Foundation

/// An alert scheduled to remind the user of an upcoming event
struct EventAlert: Identifiable, Codable {
    // MARK: - Identity
    let id: UUID
    let eventId: String

    // MARK: - Scheduling
    let event: CalendarEvent
    let scheduledTime: Date
    let leadTime: TimeInterval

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

/// Snooze options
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
        case .untilEvent: return nil
        case .custom(let interval): return interval
        }
    }

    static var allCases: [SnoozeOption] {
        [.oneMinute, .fiveMinutes, .untilEvent]
    }
}
