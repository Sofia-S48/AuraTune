
import Foundation
// SpotifyService handles communication with the Spotify Web API.
// It creates a new playlist for the authenticated Spotify user,
// searches for matching tracks, and adds those tracks to the playlist.
struct SpotifyService {
// Base URL used for requests to the Spotify Web API.
    // All playlist creation, track search, and playlist-item requests use Spotify's Web API base URL.
    private let baseURL = "https://api.spotify.com/v1"

    // MARK: - Create Spotify Playlist
// Creates a Spotify playlist using the authenticated user's access token.
// The method first sends a request to create a new playlist.
// It then searches Spotify for each song provided by the application,
// collects the matching Spotify track URIs, and adds them to the playlist.
// Finally, it returns the playlist's Spotify URL.
    func createPlaylist(
        songs: [Song],
        accessToken: String
    ) async throws -> URL {

        // 1. Create a playlist for the authenticated user
// Endpoint used to create a new playlist for the currently authenticated user.
        let playlistURL = URL(
            string: "\(baseURL)/me/playlists"
        )!
// Configures the HTTP POST request, including the access token
// in the Authorization header and JSON as the request content type.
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
// Defines the playlist's name, description, and visibility.
// This information is encoded into JSON before being sent to Spotify.
        let playlistBody = CreatePlaylistRequest(
            name: "AuraTune Recommendations",
            description: "A personalized playlist created with AuraTune.",
            isPublic: true
        )

        playlistRequest.httpBody = try JSONEncoder().encode(playlistBody)
// Sends the playlist creation request and retrieves Spotify's response.
        let playlistData = try await send(playlistRequest)
// Decodes Spotify's response to retrieve the newly created playlist ID
// and its external Spotify URL.
        let playlist = try JSONDecoder().decode(
            SpotifyPlaylistResponse.self,
            from: playlistData
        )
        // 3. Search Spotify for each recommended song
// Stores the Spotify URI of each track successfully found through search.
// These URIs are required when adding songs to the playlist.      
        var trackURIs: [String] = []
// Searches Spotify for each recommended song using its title and artist.
// Only tracks that Spotify successfully matches are added to trackURIs.
        for song in songs {
            if let uri = try await searchTrack(
                title: song.title,
                artist: song.artist,
                accessToken: accessToken
            ) {
                trackURIs.append(uri)
            }
        }

        // Spotify cannot create a useful AuraTune playlist if none of the recommended songs match.
        guard !trackURIs.isEmpty else {
            throw SpotifyServiceError.noTracksFound
        }

        // 4. Add the matching tracks to the playlist
        // Endpoint used to add the selected tracks to the newly created playlist.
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
// Retrieves and validates the external Spotify playlist URL.
// This URL is returned to the view controller for navigation to
// the playlist success screen.
        guard let url = URL(string: playlist.external_urls.spotify) else {
            throw SpotifyServiceError.invalidPlaylistURL
        }

        return url
    }

    // MARK: - Search Spotify Tracks
// Searches Spotify for a specific track using its title and artist.
// Builds the search URL with query parameters, sends an authenticated
// GET request, decodes the response, and returns the first matching
// track's Spotify URI.
// Returns nil if no matching track is found.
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

        // Decode the search response and use its first matching track URI, if one exists.
        let result = try JSONDecoder().decode(
            SpotifySearchResponse.self,
            from: data
        )

        return result.tracks.items.first?.uri
    }

    // MARK: - Send API Request
// Central method used to send HTTP requests to Spotify.
// It awaits the URLSession response, verifies that it is an HTTP response,
// and checks whether the status code indicates success.
// If Spotify returns an unsuccessful status code, the response body
// is included in a SpotifyServiceError.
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
// Data structures used to encode requests and decode responses
// exchanged with the Spotify Web API.
// Minimal user model retained for decoding a Spotify user identifier where needed.
private struct SpotifyUser: Decodable {
    let id: String
}
// Represents the JSON body required when creating a Spotify playlist.
// CodingKeys maps isPublic to Spotify's expected JSON key, "public".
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
// Represents the relevant information returned after Spotify
// successfully creates a playlist.
private struct SpotifyPlaylistResponse: Decodable {
    let id: String
    let external_urls: SpotifyExternalURLs
}

// Contains the external Spotify URL returned for the created playlist.
private struct SpotifyExternalURLs: Decodable {
    let spotify: String
}
// Represents the response returned by Spotify's track search endpoint.
private struct SpotifySearchResponse: Decodable {
    let tracks: SpotifyTrackResults
}

// Wraps the list of matching tracks in Spotify's search response.
private struct SpotifyTrackResults: Decodable {
    let items: [SpotifyTrack]
}

// Holds the Spotify URI required when adding a track to a playlist.
private struct SpotifyTrack: Decodable {
    let uri: String
}
// Represents the request body used to add tracks to a Spotify playlist.
// Contains the Spotify URIs of the tracks that should be added.
private struct AddTracksRequest: Encodable {
    let uris: [String]
}

// MARK: - Errors
// Defines the possible errors that can occur during Spotify API operations.
// LocalizedError provides readable descriptions that can be displayed
// by the application's user interface.

enum SpotifyServiceError: LocalizedError {
    case invalidURL
    case invalidResponse
    case noTracksFound
    case invalidPlaylistURL
    case apiError(Int, String)
// Converts each SpotifyServiceError case into a readable message
// so the application can explain what went wrong to the user.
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
