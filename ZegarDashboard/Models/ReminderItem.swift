//
//  ReminderItem.swift
//  ZegarDashboard
//
//  A lightweight model representing an incomplete reminder from Apple Reminders.
//

import Foundation

struct ReminderItem: Identifiable {
    let id: String
    let title: String
    let dueDate: Date?
    let calendarName: String
}

struct ReminderCalendar: Identifiable {
    let id: String   // EKCalendar.calendarIdentifier
    let name: String
}
