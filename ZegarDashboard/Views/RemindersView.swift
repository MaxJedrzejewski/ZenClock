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
    @State private var completing: Set<String> = []

    var body: some View {
        VStack(spacing: 16) {
            // Section header
            HStack {
                Image(systemName: "checklist")
                    .foregroundStyle(.blue)
                Text("Reminders")
                    .fontWeight(.semibold)

                if reminderManager.isAuthorized && !reminderManager.availableCalendars.isEmpty {
                    Menu {
                        Button {
                            Task { await reminderManager.selectCalendar(id: nil) }
                        } label: {
                            Label("All", systemImage: reminderManager.selectedCalendarID == nil ? "checkmark" : "tray.2")
                        }
                        Divider()
                        ForEach(reminderManager.availableCalendars) { calendar in
                            Button {
                                Task { await reminderManager.selectCalendar(id: calendar.id) }
                            } label: {
                                Label(calendar.name, systemImage: reminderManager.selectedCalendarID == calendar.id ? "checkmark" : "folder")
                            }
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Text(selectedFolderName)
                                .font(.caption)
                            Image(systemName: "chevron.down")
                                .font(.caption2)
                        }
                        .fixedSize(horizontal: true, vertical: false)
                        .foregroundStyle(.white.opacity(0.4))
                        .padding(.vertical, 8)
                        .padding(.horizontal, 10)
                        .contentShape(Rectangle())
                    }
                }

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

            Spacer(minLength: 0)
        }
        .padding()
    }

    private var selectedFolderName: String {
        guard let id = reminderManager.selectedCalendarID else { return "All" }
        return reminderManager.availableCalendars.first { $0.id == id }?.name ?? "All"
    }

    // MARK: - Reminder List

    private var reminderList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(reminderManager.reminders) { reminder in
                    reminderRow(reminder)
                }
            }
        }
    }

    private func reminderRow(_ reminder: ReminderItem) -> some View {
        let isCompleting = completing.contains(reminder.id)

        return HStack(alignment: .top, spacing: 10) {
            Button {
                guard !completing.contains(reminder.id) else { return }
                withAnimation(.spring(duration: 0.3)) {
                    completing.insert(reminder.id)
                }
                Task {
                    try? await Task.sleep(for: .milliseconds(650))
                    withAnimation(.easeOut(duration: 0.4)) {
                        reminderManager.complete(id: reminder.id)
                    }
                }
            } label: {
                Image(systemName: isCompleting ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 14))
                    .foregroundStyle(isCompleting ? .green : .blue.opacity(0.8))
                    .padding(.top, 2)
                    .animation(.spring(duration: 0.3), value: isCompleting)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(reminder.title)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(isCompleting ? 0.4 : 0.9))
                    .strikethrough(isCompleting, color: .white.opacity(0.4))
                    .animation(.easeOut(duration: 0.3), value: isCompleting)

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
        .transition(.asymmetric(
            insertion: .opacity,
            removal: .opacity.combined(with: .move(edge: .trailing))
        ))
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
