//
//  WeatherManager.swift
//  ZegarDashboard
//
//  Fetches current weather and daily forecast using Apple WeatherKit.
//
//  IMPORTANT: You must enable the "WeatherKit" capability in your
//  Xcode target's Signing & Capabilities tab for this to work.
//  Your App ID also needs the WeatherKit service enabled in the
//  Apple Developer portal.
//

import Foundation
import WeatherKit
import CoreLocation

@Observable
class WeatherManager {
    var temperature: String = "--"
    var conditionDescription: String = ""
    var symbolName: String = "cloud.fill"
    var highTemperature: String = "--"
    var lowTemperature: String = "--"
    var isLoading: Bool = false
    var errorMessage: String?

    private let weatherService = WeatherService.shared

    /// Fetches current weather and today's high/low for the given location
    @MainActor
    func fetchWeather(for location: CLLocation) async {
        isLoading = true
        errorMessage = nil

        do {
            let (current, daily) = try await weatherService.weather(
                for: location,
                including: .current, .daily
            )

            let formatter = MeasurementFormatter()
            formatter.numberFormatter.maximumFractionDigits = 0

            temperature = formatter.string(from: current.temperature)
            conditionDescription = current.condition.description
            symbolName = current.symbolName

            if let today = daily.first {
                highTemperature = formatter.string(from: today.highTemperature)
                lowTemperature = formatter.string(from: today.lowTemperature)
            }

            isLoading = false
        } catch {
            errorMessage = "Unable to load weather"
            isLoading = false
        }
    }
}
