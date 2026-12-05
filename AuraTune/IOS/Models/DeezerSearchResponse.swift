import Foundation

struct DeezerSearchResponse: Decodable {
    let total: Int
    let tracks: [Song]
}

