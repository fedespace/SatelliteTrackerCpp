//
//  LocationService.swift
//  SatelliteTracker
//
//  Created by Federica Lombardo on 31/08/2026.
//

import SwiftUI
import CoreLocation
import Combine

@MainActor
class LocationService: ObservableObject {
    @Published var latitude: String?
    @Published var longitude: String?
    @Published var altitude: String?
    @Published var location: CLLocationCoordinate2D?
    var error = ""
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    
    func requestLocation() async -> (lat: String?, lon: String?, alt: String?) {
        do {
            for try await update in CLLocationUpdate.liveUpdates() {
                if update.authorizationDenied {
                    print("Authorisation was not granted")
                    break
                }
                
                if let current = update.location {
                    location = current.coordinate
                    latitude = String(format: "%.2f", current.coordinate.latitude)
                    longitude = String(format: "%.2f", current.coordinate.longitude)
                    altitude = String(format: "%.2f", current.altitude)
                    
                    return (latitude, longitude, altitude)
                }
            }
        } catch {
            print("Location error: \(error)")
        }
        return (nil, nil, nil)
    }
}
