import Foundation

// Represents the backend response returned after searching Deezer.
// Decodable allows JSONDecoder to convert the response into this Swift model.
struct DeezerSearchResponse: Decodable {
    // Total number of matching tracks reported by Deezer.
    let total: Int
    // Track results formatted by the AuraTune backend.
    let tracks: [Song]
}

// Stores the song information needed to display a result and play its preview.
struct Song: Decodable {
    let deezerID: Int
    let title: String
    let artist: String
    // Optional because a track may not include an album-cover image.
    let albumCoverURL: String?
    // Optional because Deezer does not provide a preview for every track.
    let previewURL: String?
    
    // Maps the backend's JSON field names to the Swift property names above.
    enum CodingKeys: String, CodingKey {
        case deezerID = "id"
        case title
        case artist
        case albumCoverURL = "album_cover"
        case previewURL = "preview"
    }
}
