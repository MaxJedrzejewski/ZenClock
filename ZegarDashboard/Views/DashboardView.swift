//
//  DashboardView.swift
//  ZegarDashboard
//
//  Main dashboard layout: clock occupies 3/4 of the screen width,
//  weather and reminders share a sidebar on the right 1/4.
//  Dark "Nightstand" theme optimized for iPad landscape.
//

import SwiftUI
import CoreLocation

struct DashboardView: View {
    @State private var viewModel = DashboardViewModel()

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                // Clock area — 75% of the screen width
                ClockView(currentDate: viewModel.currentDate)
                    .frame(width: geometry.size.width * 0.75)

                // Sidebar — 25% of the screen width
                sidebar
                    .frame(width: geometry.size.width * 0.25)
                    .background(.white.opacity(0.05))
            }
        }
        .background(.black)
        .preferredColorScheme(.dark)
        .persistentSystemOverlays(.hidden)
        .onAppear {
            viewModel.start()
        }
        .onDisappear {
            viewModel.stop()
        }
    }

    // MARK: - Sidebar

    private var sidebar: some View {
        VStack(spacing: 0) {
            WeatherView(
                weatherManager: viewModel.weatherManager,
                cityName: viewModel.locationManager.cityName,
                locationAuthorized: isLocationAuthorized
            )

            Divider()
                .overlay(.white.opacity(0.15))

            RemindersView(reminderManager: viewModel.reminderManager)
                .frame(maxHeight: .infinity)
        }
    }

    /// Whether location services have been authorized
    private var isLocationAuthorized: Bool {
        let status = viewModel.locationManager.authorizationStatus
        return status == .authorizedWhenInUse || status == .authorizedAlways
    }
}

#Preview {
    DashboardView()
}
