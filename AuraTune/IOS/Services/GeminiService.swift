import Foundation

//Even simpler than the other services as we dont use multi-part form-data, just a GeminiRequest struct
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

        let (data, _) = try await URLSession.shared.data(for: request)

        return try JSONDecoder().decode(
            GeminiSongResponse.self,
            from: data
        )
    }
}