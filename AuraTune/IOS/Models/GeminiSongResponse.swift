import Foundation

//Same situation as face expression, we need sub-structs to hold the data for each song recommendation
//as that's the response from the API call to Gemini (it holds a list of recommended songs)
struct GeminiSongResponse: Codable {
    let success: Bool
    let data: SongRecommendations?
    let message: String?
}

struct SongRecommendations: Codable {
    let songs: [RecommendedSong]
}

struct RecommendedSong: Codable {
    let artist: String
    let title: String
}
