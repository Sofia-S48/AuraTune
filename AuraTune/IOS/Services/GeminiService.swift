
import Foundation

//Same error response we have in our service, where it's not a failure but rather a successful
//response
// Represents backend/Gemini failures in terms the iOS app can display to the user.
// Represents backend/Gemini failures in terms the iOS app can display to the user.
enum GeminiServiceError: LocalizedError {
    case highDemand
    case unavailable
    case serverError(String)

    var errorDescription: String? {
        switch self {
        case .highDemand:
            return "Gemini has reached its usage limit or is experiencing high demand. Please try again later."

        case .unavailable:
            return "Gemini is temporarily unavailable due to high server demand. Please try again shortly."

        case .serverError(let message):
            return message
        }
    }
}

//Exact same logic as other APIs, ping our server with respective URL and handle responses
// Sends the collected voice transcript, weather description, and detected emotion to AuraTune's backend.
// Sends the collected voice transcript, weather description, and detected emotion to AuraTune's backend.
struct GeminiService {

    // Encodes the personalization inputs as JSON, posts them to FastAPI, and decodes its response.
    // Encodes the personalization inputs as JSON, posts them to FastAPI, and decodes its response.
    func generateSongs(requestBody: GeminiRequest) async throws -> GeminiSongResponse {

        let url = URL(string: "\(APIConfig.baseURL)/gemini/generate-songs")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        // Match the JSON structure expected by the backend GeminiRequest model.
        // Match the JSON structure expected by the backend GeminiRequest model.
        request.httpBody = try JSONEncoder().encode(requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw GeminiServiceError.serverError(
                "Invalid response from the server."
            )
        }

        // Handle unsuccessful HTTP responses before decoding success.
        guard (200...299).contains(httpResponse.statusCode) else {

            if httpResponse.statusCode == 429 {
                throw GeminiServiceError.highDemand
            }

            if httpResponse.statusCode == 503 {
                throw GeminiServiceError.unavailable
            }

            // FastAPI sends its error message in a "detail" field.
            let errorBody = try? JSONSerialization.jsonObject(
                with: data
            ) as? [String: Any]

            let message = errorBody?["detail"] as? String
                ?? "Playlist generation failed. Please try again."

            throw GeminiServiceError.serverError(message)
        }

        // Decode the backend's success/message/data response into the iOS model.
        // Decode the backend's success/message/data response into the iOS model.
        return try JSONDecoder().decode(
            GeminiSongResponse.self,
            from: data
        )
    }
}
