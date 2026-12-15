import Foundation

//Same situation as face expression, we need sub-structs to hold the data for each song recommendation
//as that's the response from the API call to Gemini (it holds a list of recommended songs)
// Decodes the backend's Gemini result, including its status, optional recommendation data, and message.
struct GeminiSongResponse: Codable {
    let success: Bool
    let data: SongRecommendations?
    let message: String?
}

// Groups the list of songs returned inside the response's data object.
struct SongRecommendations: Codable {
    let songs: [RecommendedSong]
}

// One recommendation produced by Gemini; Deezer later searches using both fields.
struct RecommendedSong: Codable {
    let artist: String
    let title: String
}
