
import Foundation

struct DeezerService {

    // Search for songs
    func searchTracks(query: String, limit: Int = 10) async throws -> DeezerSearchResponse {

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

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        return try JSONDecoder().decode(DeezerSearchResponse.self, from: data)
    }

    // Get an individual song
    func getTrack(id: Int) async throws -> Song {

        let url = URL(
            string: "\(APIConfig.baseURL)/deezer/track/\(id)"
        )!

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        return try JSONDecoder().decode(Song.self, from: data)
    }
}
