import Foundation

//Holds the response from the API call to Face++
struct FaceExpressionResponse: Codable {
    let success: Bool
    //Optional, as the API either returns a message error or the dominant emotion
    let dominantEmotion: String?
    let message: String?

    enum CodingKeys: String, CodingKey {
        case success
        case dominantEmotion = "dominant_emotion"
        case message
    }
}