
import Foundation

// Handles requests to AuraTune's backend Deezer endpoints.
struct DeezerService {

    // Search for songs
    func searchTracks(query: String, limit: Int = 10) async throws -> DeezerSearchResponse {

        // Build the search URL and attach the requested song query and result limit.
        var components = URLComponents(
            string: "\(APIConfig.baseURL)/deezer/search"
        )!

        components.queryItems = [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "limit", value: String(limit))
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }

        // Send the request asynchronously and wait for the backend response.
        let (data, response) = try await URLSession.shared.data(from: url)

        // Check that the server returned a successful HTTP status before decoding.
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        // Convert the JSON search results into the app's DeezerSearchResponse model.
        return try JSONDecoder().decode(DeezerSearchResponse.self, from: data)
    }

    // Get an individual song
    func getTrack(id: Int) async throws -> Song {

        // Build the detail endpoint using the ID of the selected Deezer track.
        let url = URL(
            string: "\(APIConfig.baseURL)/deezer/track/\(id)"
        )!

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        // Decode the returned track details into the Song model.
        return try JSONDecoder().decode(Song.self, from: data)
    }
}
