import Foundation
//In our case, because we handle the gemini API in our helper MusicRecommendationViewModel class struct,
//We turn the attributes of it into the responses from transcript, weather and emotion, so, in our service
//we need to pass and object that holds all 3
// Request body sent to the AuraTune backend when Gemini generates song recommendations.
// The three fields combine the user's spoken preferences with current weather and detected mood.
struct GeminiRequest: Codable {
    let transcript: String
    let weather: String
    let emotion: String
}