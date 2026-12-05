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
    }

    func locationManagerDidChangeAuthorization(
        _ manager: CLLocationManager
    ) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()

        case .denied, .restricted:
            viewModel.errorMessage = "Location permission is required for weather."

        default:
            break
        }
    }

    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        guard let location = locations.first else { return }

        Task {
            await viewModel.fetchWeather(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude
            )

            if let weather = viewModel.weather {
                print("Weather retrieved: \(weather.weatherDescription)")
            } else {
                print(viewModel.errorMessage ?? "Weather unavailable")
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
