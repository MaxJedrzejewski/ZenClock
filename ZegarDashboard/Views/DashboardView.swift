//
//  DashboardView.swift
//  ZegarDashboard
//
//  Main dashboard layout: clock occupies the top half of the screen,
//  weather and reminders split the bottom half side-by-side.
//  Dark "Nightstand" theme optimized for iPad landscape.
//

import SwiftUI
import CoreLocation

struct DashboardView: View {
    @State private var viewModel = DashboardViewModel()

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Clock area — top half of the screen
                ClockView(currentDate: viewModel.currentDate)
                    .frame(height: geometry.size.height * 0.60)

                // Bottom — weather and reminders side-by-side
                bottomWidgets
                    .frame(height: geometry.size.height * 0.40)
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

    // MARK: - Bottom Widgets

    private var bottomWidgets: some View {
        HStack(spacing: 0) {
            WeatherView(
                weatherManager: viewModel.weatherManager,
                cityName: viewModel.locationManager.cityName,
                locationAuthorized: isLocationAuthorized
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.white.opacity(0.05))

            Divider()
                .overlay(.white.opacity(0.15))

            RemindersView(reminderManager: viewModel.reminderManager)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.white.opacity(0.05))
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
