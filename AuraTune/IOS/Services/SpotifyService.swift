
import Foundation

struct SpotifyService {

    private let baseURL = "https://api.spotify.com/v1"

    // MARK: - Create Spotify Playlist

    func createPlaylist(
        songs: [Song],
        accessToken: String
    ) async throws -> URL {

        // 1. Create a playlist for the authenticated user

        let playlistURL = URL(
            string: "\(baseURL)/me/playlists"
        )!

        var playlistRequest = URLRequest(url: playlistURL)

        playlistRequest.httpMethod = "POST"

        playlistRequest.setValue(
            "Bearer \(accessToken)",
            forHTTPHeaderField: "Authorization"
        )

        playlistRequest.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        let playlistBody = CreatePlaylistRequest(
            name: "AuraTune Recommendations",
            description: "A personalized playlist created with AuraTune.",
            isPublic: true
        )

        playlistRequest.httpBody = try JSONEncoder().encode(playlistBody)

        let playlistData = try await send(playlistRequest)

        let playlist = try JSONDecoder().decode(
            SpotifyPlaylistResponse.self,
            from: playlistData
        )
        // 3. Search Spotify for each recommended song
        var trackURIs: [String] = []

        for song in songs {
            if let uri = try await searchTrack(
                title: song.title,
                artist: song.artist,
                accessToken: accessToken
            ) {
                trackURIs.append(uri)
            }
        }

        guard !trackURIs.isEmpty else {
            throw SpotifyServiceError.noTracksFound
        }

        // 4. Add the matching tracks to the playlist
        let addURL = URL(
            string: "\(baseURL)/playlists/\(playlist.id)/items"
        )!

        var addRequest = URLRequest(url: addURL)
        addRequest.httpMethod = "POST"
        addRequest.setValue(
            "Bearer \(accessToken)",
            forHTTPHeaderField: "Authorization"
        )
        addRequest.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        addRequest.httpBody = try JSONEncoder().encode(
            AddTracksRequest(uris: trackURIs)
        )

        _ = try await send(addRequest)

        // 5. Return the Spotify playlist URL
        guard let url = URL(string: playlist.external_urls.spotify) else {
            throw SpotifyServiceError.invalidPlaylistURL
        }

        return url
    }

    // MARK: - Search Spotify Tracks

    private func searchTrack(
        title: String,
        artist: String,
        accessToken: String
    ) async throws -> String? {

        var components = URLComponents(
            string: "\(baseURL)/search"
        )!

        components.queryItems = [
            URLQueryItem(
                name: "q",
                value: "track:\(title) artist:\(artist)"
            ),
            URLQueryItem(name: "type", value: "track"),
            URLQueryItem(name: "limit", value: "1")
        ]

        guard let url = components.url else {
            throw SpotifyServiceError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(
            "Bearer \(accessToken)",
            forHTTPHeaderField: "Authorization"
        )

        let data = try await send(request)

        let result = try JSONDecoder().decode(
            SpotifySearchResponse.self,
            from: data
        )

        return result.tracks.items.first?.uri
    }

    // MARK: - Send API Request

    private func send(_ request: URLRequest) async throws -> Data {

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw SpotifyServiceError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            let message = String(
                data: data,
                encoding: .utf8
            ) ?? "Unknown Spotify API error"

            print("Spotify API Error:", httpResponse.statusCode, message)

            throw SpotifyServiceError.apiError(
                httpResponse.statusCode,
                message
            )
        }

        return data
    }
}

// MARK: - Spotify Models

private struct SpotifyUser: Decodable {
    let id: String
}

private struct CreatePlaylistRequest: Encodable {
    let name: String
    let description: String

    // Spotify expects the JSON key "public"
    enum CodingKeys: String, CodingKey {
        case name
        case description
        case isPublic = "public"
    }

    let isPublic: Bool
}

private struct SpotifyPlaylistResponse: Decodable {
    let id: String
    let external_urls: SpotifyExternalURLs
}

private struct SpotifyExternalURLs: Decodable {
    let spotify: String
}

private struct SpotifySearchResponse: Decodable {
    let tracks: SpotifyTrackResults
}

private struct SpotifyTrackResults: Decodable {
    let items: [SpotifyTrack]
}

private struct SpotifyTrack: Decodable {
    let uri: String
}

private struct AddTracksRequest: Encodable {
    let uris: [String]
}

// MARK: - Errors

enum SpotifyServiceError: LocalizedError {
    case invalidURL
    case invalidResponse
    case noTracksFound
    case invalidPlaylistURL
    case apiError(Int, String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The Spotify URL is invalid."

        case .invalidResponse:
            return "Spotify returned an invalid response."

        case .noTracksFound:
            return "Spotify couldn't find any of your recommended songs."

        case .invalidPlaylistURL:
            return "The playlist was created, but its URL couldn't be retrieved."

        case .apiError(let code, let message):
            return "Spotify error (\(code)): \(message)"
        }
    }
}
