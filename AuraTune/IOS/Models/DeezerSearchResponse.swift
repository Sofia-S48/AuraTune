import Foundation

struct DeezerSearchResponse: Decodable {
    let total: Int
    let tracks: [Song]
}

struct Song: Decodable {
    let deezerID: Int
    let title: String
    let artist: String
    let albumCoverURL: String?
    let previewURL: String?
    
    enum CodingKeys: String, CodingKey {
        case deezerID = "id"
        case title
        case artist
        case albumCoverURL = "album_cover"
        case previewURL = "preview"
    }
}
