//
//  WeatherManager.swift
//  ZegarDashboard
//
//  Fetches current weather and daily forecast using Open-Meteo (free, no API key).
//  https://open-meteo.com
//

import Foundation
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

    private let useFahrenheit: Bool = Locale.current.measurementSystem == .us

    @MainActor
    func fetchWeather(for location: CLLocation) async {
        isLoading = true
        errorMessage = nil

        let lat = location.coordinate.latitude
        let lon = location.coordinate.longitude
        let unit = useFahrenheit ? "fahrenheit" : "celsius"
        let urlString = "https://api.open-meteo.com/v1/forecast"
            + "?latitude=\(lat)&longitude=\(lon)"
            + "&current=temperature_2m,weather_code"
            + "&daily=temperature_2m_max,temperature_2m_min"
            + "&temperature_unit=\(unit)&timezone=auto&forecast_days=1"

        guard let url = URL(string: urlString) else {
            errorMessage = "Unable to load weather"
            isLoading = false
            return
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)

            let symbol = useFahrenheit ? "°F" : "°C"
            temperature = "\(Int(response.current.temperature2m.rounded()))\(symbol)"
            conditionDescription = wmoDescription(response.current.weatherCode)
            symbolName = wmoSymbol(response.current.weatherCode)

            if let high = response.daily.temperature2mMax.first,
               let low = response.daily.temperature2mMin.first {
                highTemperature = "\(Int(high.rounded()))\(symbol)"
                lowTemperature = "\(Int(low.rounded()))\(symbol)"
            }

            isLoading = false
        } catch {
            errorMessage = "Unable to load weather"
            isLoading = false
        }
    }

    // MARK: - WMO Weather Code Mappings

    private func wmoDescription(_ code: Int) -> String {
        switch code {
        case 0:       return "Clear Sky"
        case 1:       return "Mainly Clear"
        case 2:       return "Partly Cloudy"
        case 3:       return "Overcast"
        case 45, 48:  return "Foggy"
        case 51:      return "Light Drizzle"
        case 53:      return "Drizzle"
        case 55:      return "Heavy Drizzle"
        case 61:      return "Light Rain"
        case 63:      return "Rain"
        case 65:      return "Heavy Rain"
        case 71:      return "Light Snow"
        case 73:      return "Snow"
        case 75:      return "Heavy Snow"
        case 77:      return "Snow Grains"
        case 80:      return "Rain Showers"
        case 81:      return "Heavy Showers"
        case 82:      return "Violent Showers"
        case 85, 86:  return "Snow Showers"
        case 95:      return "Thunderstorm"
        case 96, 99:  return "Thunderstorm & Hail"
        default:      return "Unknown"
        }
    }

    private func wmoSymbol(_ code: Int) -> String {
        switch code {
        case 0, 1:    return "sun.max.fill"
        case 2:       return "cloud.sun.fill"
        case 3:       return "cloud.fill"
        case 45, 48:  return "cloud.fog.fill"
        case 51...55: return "cloud.drizzle.fill"
        case 61...65: return "cloud.rain.fill"
        case 71...77: return "cloud.snow.fill"
        case 80...82: return "cloud.heavyrain.fill"
        case 85, 86:  return "cloud.snow.fill"
        case 95:      return "cloud.bolt.fill"
        case 96, 99:  return "cloud.bolt.rain.fill"
        default:      return "cloud.fill"
        }
    }
}

// MARK: - Open-Meteo Response Models

private struct OpenMeteoResponse: Decodable {
    let current: Current
    let daily: Daily

    struct Current: Decodable {
        let temperature2m: Double
        let weatherCode: Int

        enum CodingKeys: String, CodingKey {
            case temperature2m = "temperature_2m"
            case weatherCode = "weather_code"
        }
    }

    struct Daily: Decodable {
        let temperature2mMax: [Double]
        let temperature2mMin: [Double]

        enum CodingKeys: String, CodingKey {
            case temperature2mMax = "temperature_2m_max"
            case temperature2mMin = "temperature_2m_min"
        }
    }
}
