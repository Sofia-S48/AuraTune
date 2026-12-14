
import Foundation

//Same error response we have in our service, where it's not a failure but rather a successful
//response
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
struct GeminiService {

    func generateSongs(requestBody: GeminiRequest) async throws -> GeminiSongResponse {

        let url = URL(string: "\(APIConfig.baseURL)/gemini/generate-songs")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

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

        return try JSONDecoder().decode(
            GeminiSongResponse.self,
            from: data
        )
    }
}
