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
                await fetchReminders()
            }
        } catch {
            isAuthorized = false
        }
    }

    /// Fetches all incomplete reminders from every calendar
    @MainActor
    func fetchReminders() async {
        guard isAuthorized else { return }
        isLoading = true

        let predicate = store.predicateForIncompleteReminders(
            withDueDateStarting: nil,
            ending: nil,
            calendars: nil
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
