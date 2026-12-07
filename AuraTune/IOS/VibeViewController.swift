//
//  VibeViewController.swift
//  AuraTune
//
//  Created by sofia Saldumbide on 2026-12-04.
//


import UIKit
import CoreLocation

class VibeViewController: UIViewController, CLLocationManagerDelegate {

    let viewModel = MusicRecommendationViewModel()
    private let locationManager = CLLocationManager()

    override func viewDidLoad() {
        super.viewDidLoad()

        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        print("Starting weather request...")
    }

    func locationManagerDidChangeAuthorization(
        _ manager: CLLocationManager
    ) {
        print("Authorization status: \(manager.authorizationStatus.rawValue)")

        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            print("Location authorized. Requesting location...")
            manager.requestLocation()

        case .denied, .restricted:
            print("Location permission denied.")
            viewModel.errorMessage = "Location permission is required for weather."

        default:
            print("Waiting for location permission...")
            break
        }
    }
    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        print("Location received!")

        guard let location = locations.first else {
            print("No location found.")
            return
        }

        print("Latitude: \(location.coordinate.latitude)")
        print("Longitude: \(location.coordinate.longitude)")
        print("Sending weather request...")

        Task {
            await viewModel.fetchWeather(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude
            )

            print("Weather request finished.")

            if let weather = viewModel.weather {
                print("Weather retrieved: \(weather.weatherDescription)")
            } else {
                print("Weather error: \(viewModel.errorMessage ?? "Unknown error")")
            }
        }
    }

    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        viewModel.errorMessage = "Location error: \(error.localizedDescription)"
        print(viewModel.errorMessage ?? "")
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "GoToMic",
           let destination = segue.destination as? PreferencesViewController{
            destination.viewModel = viewModel
        }
    }
}
