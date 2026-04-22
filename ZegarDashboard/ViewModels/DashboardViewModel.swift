//
//  DashboardViewModel.swift
//  ZegarDashboard
//
//  Central coordinator: owns the clock timer and all sub-managers
//  (location, weather, reminders). Call start() on appear and stop() on disappear.
//

import Foundation
import SwiftUI

@MainActor
@Observable
class DashboardViewModel {
    /// Current date/time — updated every second by the clock timer
    var currentDate = Date()

    // Sub-managers
    let locationManager = LocationManager()
    let weatherManager = WeatherManager()
    let reminderManager = ReminderManager()

    private var clockTimer: Timer?
    private var weatherRefreshTimer: Timer?

    /// Starts all timers and requests necessary permissions
    func start() {
        // 1. Clock timer — fires every second
        clockTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let viewModel = self else { return }
            Task { @MainActor in
                viewModel.currentDate = Date()
            }
        }

        // 2. Weather refresh timer — fires every 15 minutes
        weatherRefreshTimer = Timer.scheduledTimer(withTimeInterval: 900, repeats: true) { [weak self] _ in
            guard let viewModel = self else { return }
            Task { @MainActor in
                viewModel.refreshWeather()
            }
        }

        // 3. When a location fix arrives, fetch weather immediately
        locationManager.onLocationUpdate = { [weak self] location in
            guard let self else { return }
            Task { @MainActor in
                await self.weatherManager.fetchWeather(for: location)
            }
        }

        // 4. Request location permission (weather fetches once location arrives)
        locationManager.requestAuthorization()

        // 5. Request reminder access and load data
        Task {
            await reminderManager.requestAccess()
        }
    }

    /// Invalidates all timers
    func stop() {
        clockTimer?.invalidate()
        clockTimer = nil
        weatherRefreshTimer?.invalidate()
        weatherRefreshTimer = nil
    }

    /// Re-fetches weather using the most recent location
    func refreshWeather() {
        guard let location = locationManager.location else { return }
        Task {
            await weatherManager.fetchWeather(for: location)
        }
    }
}
