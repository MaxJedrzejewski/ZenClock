//
//  WeatherView.swift
//  ZegarDashboard
//
//  Sidebar section showing current weather: temperature, condition icon,
//  daily high/low, and the detected city name.
//  Handles empty states for denied location access and loading errors.
//

import SwiftUI

struct WeatherView: View {
    let weatherManager: WeatherManager
    let cityName: String
    let locationAuthorized: Bool

    var body: some View {
        VStack(spacing: 16) {
            // Section header
            HStack {
                Image(systemName: "cloud.sun.fill")
                    .foregroundStyle(.yellow)
                Text("Weather")
                    .fontWeight(.semibold)
                Spacer()
            }
            .font(.headline)
            .foregroundStyle(.white.opacity(0.8))

            if !locationAuthorized {
                // Location not authorized
                emptyState(
                    icon: "location.slash.fill",
                    message: "Location access required\nfor weather data"
                )
            } else if weatherManager.isLoading {
                ProgressView()
                    .tint(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            } else if let error = weatherManager.errorMessage {
                emptyState(icon: "exclamationmark.icloud.fill", message: error)
            } else {
                weatherContent
            }
        }
        .padding()
    }

    // MARK: - Weather Content

    private var weatherContent: some View {
        VStack(spacing: 12) {
            // Current temperature + condition icon
            HStack(spacing: 12) {
                Image(systemName: weatherManager.symbolName)
                    .font(.system(size: 36))
                    .symbolRenderingMode(.multicolor)

                Text(weatherManager.temperature)
                    .font(.system(size: 42, weight: .light))
                    .monospacedDigit()
            }
            .foregroundStyle(.white)

            // Condition description (e.g. "Partly Cloudy")
            Text(weatherManager.conditionDescription)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))

            // High / Low temperatures
            HStack(spacing: 16) {
                Label(weatherManager.highTemperature, systemImage: "arrow.up")
                    .font(.subheadline)
                Label(weatherManager.lowTemperature, systemImage: "arrow.down")
                    .font(.subheadline)
            }
            .foregroundStyle(.white.opacity(0.6))

            // City name
            if !cityName.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: "location.fill")
                        .font(.caption2)
                    Text(cityName)
                        .font(.caption)
                }
                .foregroundStyle(.white.opacity(0.4))
            }
        }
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
        .padding(.vertical, 8)
    }
}
