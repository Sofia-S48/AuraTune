
import Foundation

// Handles requests to AuraTune's backend for current weather information.
struct WeatherService {

    func getWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse {

        // Build the weather endpoint URL and add the device's latitude and longitude.
        var components = URLComponents(
            string: "\(APIConfig.baseURL)/weather/"
        )!

        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude))
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }

        // Perform the network request asynchronously to avoid blocking the interface.
        let (data, response) = try await URLSession.shared.data(from: url)

        // Verify the HTTP status indicates success before attempting to decode the data.
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        // Convert the backend JSON into the WeatherResponse model used by the ViewModel.
        return try JSONDecoder().decode(WeatherResponse.self, from: data)
    }
}
