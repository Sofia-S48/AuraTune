//
//  VibeViewController.swift
//  AuraTune
//
//  Created by sofia Saldumbide on 2026-12-04.
//


import UIKit
import CoreLocation
// This view controller handles the initial stage of the AuraTune app.
// It requests the user's location and passes the coordinates to the
// MusicRecommendationViewModel so that weather information can be retrieved.

class VibeViewController: UIViewController, CLLocationManagerDelegate {

    // Shared ViewModel used to store and manage the information collected
    // throughout the recommendation process, including weather, mood,
    // voice transcription, and recommended songs.

    // CLLocationManager is responsible for requesting location permission
    // and retrieving the device's current geographic coordinates.

    // Create one ViewModel here and pass this same instance through every later screen.
    let viewModel = MusicRecommendationViewModel()
    // Manages the location permission prompt and the one-time location request used for weather.
    private let locationManager = CLLocationManager()
    // Called when the view is first loaded.
    // Sets this view controller as the location manager's delegate,
    // requests permission to access the user's location, and begins
    // the location retrieval process once permission is granted.

    override func viewDidLoad() {
        super.viewDidLoad()

        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        print("Starting weather request...")
    }

    // Called whenever the user's location permission status changes.
    // Checks whether location access has been granted, denied, or is still
    // pending, and performs the appropriate action for each situation.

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

    // Called when the device successfully retrieves its location.
    // Gets the most recent location and sends its latitude and longitude
    // to the ViewModel, which uses them to request weather information.
    // Task allows the asynchronous weather request to run without blocking the UI.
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

    // Called when the location manager encounters an error.
    // Stores a readable error message in the ViewModel so the application
    // can identify why the location could not be retrieved.
    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        viewModel.errorMessage = "Location error: \(error.localizedDescription)"
        print(viewModel.errorMessage ?? "")
    }
    // Prepares the next screen before navigation occurs.
    // Passes the existing ViewModel to PreferencesViewController so that
    // information collected on this screen remains available throughout the app.

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "GoToMic",
           let destination = segue.destination as? PreferencesViewController{
            destination.viewModel = viewModel
        }
    }
}
