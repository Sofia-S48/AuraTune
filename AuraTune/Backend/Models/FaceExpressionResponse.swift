import Foundation

//Holds the response from the API call to Face++ (it holds a list of detected faces)
struct FaceExpressionResponse: Codable {
    let success: Bool
    let faces: [DetectedFace]?
    let message: String?
}

//The response from the API holds a list of faces and each with a dominant emotion and a list of emotions
//That's why this "sub-struct" is needed to hold the data for each detected face
struct DetectedFace: Codable {
    let dominantEmotion: String
    let emotions: [String: Double]

    enum CodingKeys: String, CodingKey {
        case dominantEmotion = "dominant_emotion"
        case emotions
    }
}