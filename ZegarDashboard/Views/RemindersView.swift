//
//  RemindersView.swift
//  ZegarDashboard
//
//  Sidebar section showing a scrollable list of incomplete reminders
//  fetched from Apple Reminders via EventKit.
//  Handles empty states for denied access and zero reminders.
//

import SwiftUI

struct RemindersView: View {
    let reminderManager: ReminderManager

    var body: some View {
        VStack(spacing: 16) {
            // Section header
            HStack {
                Image(systemName: "checklist")
                    .foregroundStyle(.blue)
                Text("Reminders")
                    .fontWeight(.semibold)
                Spacer()

                if !reminderManager.reminders.isEmpty {
                    Text("\(reminderManager.reminders.count)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.4))
                }
            }
            .font(.headline)
            .foregroundStyle(.white.opacity(0.8))

            if !reminderManager.isAuthorized {
                emptyState(
                    icon: "lock.shield.fill",
                    message: "Reminders access required"
                )
            } else if reminderManager.isLoading {
                ProgressView()
                    .tint(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            } else if reminderManager.reminders.isEmpty {
                emptyState(
                    icon: "checkmark.circle.fill",
                    message: "All caught up!\nNo pending reminders."
                )
            } else {
                reminderList
            }
        }
        .padding()
    }

    // MARK: - Reminder List

    private var reminderList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
                ForEach(reminderManager.reminders) { reminder in
                    reminderRow(reminder)
                }
            }
        }
    }

    private func reminderRow(_ reminder: ReminderItem) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "circle")
                .font(.system(size: 14))
                .foregroundStyle(.blue.opacity(0.8))
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 2) {
                Text(reminder.title)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.9))

                HStack(spacing: 8) {
                    if let dueDate = reminder.dueDate {
                        Label(
                            dueDate.formatted(date: .abbreviated, time: .omitted),
                            systemImage: "calendar"
                        )
                        .font(.caption2)
                    }

                    Text(reminder.calendarName)
                        .font(.caption2)
                }
                .foregroundStyle(.white.opacity(0.4))
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }

    // MARK: - Empty State

    private func emptyState(icon: String, message: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title)
                .foregroundStyle(.white.opacity(0.3))
            Text(message)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.4))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }
}
