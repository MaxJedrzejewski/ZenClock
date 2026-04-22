//
//  ReminderManager.swift
//  ZegarDashboard
//
//  Manages fetching incomplete reminders from Apple Reminders via EventKit.
//  Automatically refreshes when the reminder store changes externally.
//
//  Requires NSRemindersUsageDescription in Info.plist.
//

import Foundation
import EventKit

@Observable
class ReminderManager {
    var reminders: [ReminderItem] = []
    var availableCalendars: [ReminderCalendar] = []
    var selectedCalendarID: String? = UserDefaults.standard.string(forKey: "selectedReminderCalendarID") {
        didSet { UserDefaults.standard.set(selectedCalendarID, forKey: "selectedReminderCalendarID") }
    }
    var isAuthorized: Bool = false
    var isLoading: Bool = false

    private let store = EKEventStore()

    init() {
        // Refresh reminders when the store changes (e.g. user edits in Reminders app)
        NotificationCenter.default.addObserver(
            forName: .EKEventStoreChanged,
            object: store,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                await self.fetchReminders()
            }
        }
    }

    /// Requests full access to reminders. Fetches data on success.
    @MainActor
    func requestAccess() async {
        do {
            let granted = try await store.requestFullAccessToReminders()
            isAuthorized = granted
            if granted {
                loadAvailableCalendars()
                await fetchReminders()
            }
        } catch {
            isAuthorized = false
        }
    }

    /// Populates the list of available reminder calendars/folders
    private func loadAvailableCalendars() {
        availableCalendars = store.calendars(for: .reminder)
            .map { ReminderCalendar(id: $0.calendarIdentifier, name: $0.title) }
            .sorted { $0.name < $1.name }
    }

    /// Changes the selected folder and re-fetches reminders
    @MainActor
    func selectCalendar(id: String?) async {
        selectedCalendarID = id
        await fetchReminders()
    }

    /// Marks the reminder with the given identifier as completed and removes it from the list
    @MainActor
    func complete(id: String) {
        guard let ekReminder = store.calendarItem(withIdentifier: id) as? EKReminder else { return }
        ekReminder.isCompleted = true
        try? store.save(ekReminder, commit: true)
        reminders.removeAll { $0.id == id }
    }

    /// Fetches all incomplete reminders from every calendar
    @MainActor
    func fetchReminders() async {
        guard isAuthorized else { return }
        isLoading = true

        let calendarFilter: [EKCalendar]? = selectedCalendarID.flatMap { id in
            store.calendars(for: .reminder).first { $0.calendarIdentifier == id }.map { [$0] }
        }

        let predicate = store.predicateForIncompleteReminders(
            withDueDateStarting: nil,
            ending: nil,
            calendars: calendarFilter
        )

        let ekReminders = await withCheckedContinuation { continuation in
            store.fetchReminders(matching: predicate) { reminders in
                continuation.resume(returning: reminders ?? [])
            }
        }

        reminders = ekReminders.compactMap { reminder in
            guard let title = reminder.title, !title.isEmpty else { return nil }

            var dueDate: Date?
            if let components = reminder.dueDateComponents {
                dueDate = Calendar.current.date(from: components)
            }

            return ReminderItem(
                id: reminder.calendarItemIdentifier,
                title: title,
                dueDate: dueDate,
                calendarName: reminder.calendar.title
            )
        }

        isLoading = false
    }
}
