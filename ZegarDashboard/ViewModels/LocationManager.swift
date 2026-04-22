//
//  LocationManager.swift
//  ZegarDashboard
//
//  Handles CoreLocation services: authorization, location updates,
//  and reverse geocoding for city name display.
//
//  Requires NSLocationWhenInUseUsageDescription in Info.plist.
//

import Foundation
import CoreLocation
import MapKit

@Observable
class LocationManager: NSObject, CLLocationManagerDelegate {
    var location: CLLocation?
    var cityName: String = ""
    var authorizationStatus: CLAuthorizationStatus = .notDetermined

    /// Callback fired when a new location fix is received
    var onLocationUpdate: ((CLLocation) -> Void)?

    private let locationManager = CLLocationManager()

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
        authorizationStatus = locationManager.authorizationStatus
    }

    /// Prompts the user for "When In Use" location authorization
    func requestAuthorization() {
        locationManager.requestWhenInUseAuthorization()
    }

    // MARK: - CLLocationManagerDelegate

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let newLocation = locations.last else { return }
        location = newLocation
        manager.stopUpdatingLocation()
        onLocationUpdate?(newLocation)

        // Reverse geocode to get city name using MapKit
        Task { @MainActor in
            if let request = MKReverseGeocodingRequest(location: newLocation),
               let mapItems = try? await request.mapItems,
               let city = mapItems.first?.addressRepresentations?.cityName {
                self.cityName = city
            } else {
                self.cityName = "Unknown"
            }
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
        default:
            break
        }
    }
}
