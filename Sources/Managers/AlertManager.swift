import Foundation
import Combine

/// Manages alert scheduling and display lifecycle
@MainActor
class AlertManager: ObservableObject {

    // MARK: - Published Properties
    @Published var activeAlert: EventAlert?
    @Published var isAlertVisible: Bool = false

    // MARK: - Private Properties
    private var scheduledAlerts: [EventAlert] = []
    private var checkTimer: Timer?
    private let checkInterval: TimeInterval = 1.0  // Check every second

    // MARK: - Initialization
    init() {
        startMonitoring()
    }

    deinit {
        stopMonitoring()
    }

    // MARK: - Public Methods

    /// Schedule an alert for a calendar event
    func scheduleAlert(for event: CalendarEvent, leadTime: TimeInterval = 60) {
        // Don't schedule if event shouldn't show alert
        guard event.shouldShowAlert else { return }

        let scheduledTime = event.startTime.addingTimeInterval(-leadTime)

        // Don't schedule if already passed
        guard scheduledTime > Date() else { return }

        let alert = EventAlert(
            id: UUID(),
            eventId: event.id,
            event: event,
            scheduledTime: scheduledTime,
            leadTime: leadTime
        )

        // Remove any existing alert for this event
        scheduledAlerts.removeAll { $0.eventId == event.id }

        // Add new alert
        scheduledAlerts.append(alert)

        // Sort by scheduled time
        scheduledAlerts.sort { $0.scheduledTime < $1.scheduledTime }

        print("📅 Scheduled alert for '\(event.title)' at \(scheduledTime)")
    }

    /// Display an alert immediately
    func showAlert(_ alert: EventAlert) {
        var updatedAlert = alert
        updatedAlert.markShown()

        activeAlert = updatedAlert
        isAlertVisible = true

        print("🔔 Showing alert for '\(alert.event.title)'")
    }

    /// Dismiss the current alert
    func dismissAlert() {
        guard var alert = activeAlert else { return }

        alert.dismiss()

        // Update in scheduled alerts
        if let index = scheduledAlerts.firstIndex(where: { $0.id == alert.id }) {
            scheduledAlerts[index] = alert
        }

        activeAlert = nil
        isAlertVisible = false

        print("✅ Dismissed alert for '\(alert.event.title)'")
    }

    /// Snooze the current alert
    func snoozeAlert(duration: TimeInterval) {
        guard var alert = activeAlert else { return }

        alert.snooze(for: duration)

        // Update in scheduled alerts
        if let index = scheduledAlerts.firstIndex(where: { $0.id == alert.id }) {
            scheduledAlerts[index] = alert
        } else {
            // Add back to scheduled alerts
            scheduledAlerts.append(alert)
            scheduledAlerts.sort { $0.scheduledTime < $1.scheduledTime }
        }

        activeAlert = nil
        isAlertVisible = false

        print("⏰ Snoozed alert for '\(alert.event.title)' for \(duration) seconds")
    }

    /// Snooze until event starts
    func snoozeUntilEvent() {
        guard var alert = activeAlert else { return }

        alert.snoozeUntilEvent()

        // Update in scheduled alerts
        if let index = scheduledAlerts.firstIndex(where: { $0.id == alert.id }) {
            scheduledAlerts[index] = alert
        } else {
            scheduledAlerts.append(alert)
            scheduledAlerts.sort { $0.scheduledTime < $1.scheduledTime }
        }

        activeAlert = nil
        isAlertVisible = false

        print("⏰ Snoozed alert for '\(alert.event.title)' until event")
    }

    /// Get all scheduled alerts
    func getScheduledAlerts() -> [EventAlert] {
        scheduledAlerts.filter { $0.isActive }
    }

    /// Cancel all alerts for a specific event
    func cancelAlerts(for eventId: String) {
        scheduledAlerts.removeAll { $0.eventId == eventId }
    }

    /// Clear all alerts
    func clearAllAlerts() {
        scheduledAlerts.removeAll()
        activeAlert = nil
        isAlertVisible = false
    }

    // MARK: - Private Methods

    /// Start monitoring for due alerts
    private func startMonitoring() {
        checkTimer = Timer.scheduledTimer(
            withTimeInterval: checkInterval,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor in
                self?.checkScheduledAlerts()
            }
        }

        print("✅ Alert monitoring started")
    }

    /// Stop monitoring
    private func stopMonitoring() {
        checkTimer?.invalidate()
        checkTimer = nil

        print("⏹️ Alert monitoring stopped")
    }

    /// Check for alerts that are due to be shown
    private func checkScheduledAlerts() {
        // Don't show new alert if one is already visible
        guard !isAlertVisible else { return }

        let now = Date()

        // Find first due alert
        if let dueAlert = scheduledAlerts.first(where: { $0.isDue }) {
            showAlert(dueAlert)

            // Remove from scheduled alerts
            scheduledAlerts.removeAll { $0.id == dueAlert.id }
        }

        // Clean up old alerts (events that have ended + 5 minutes)
        let cutoffTime = now.addingTimeInterval(-300)
        scheduledAlerts.removeAll { $0.event.endTime < cutoffTime }
    }
}
