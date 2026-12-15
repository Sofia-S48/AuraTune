import Foundation

//Same logic as the FaceRecognitionService, but for audio transcription instead of face expression analysis
// Uploads the recorded M4A audio to AuraTune's backend for speech-to-text transcription.
// Uploads the recorded M4A audio to AuraTune's backend for speech-to-text transcription.
struct TranscriptionService {

    // Packages the recording as multipart form data and decodes the backend's transcription response.
    // Packages the recording as multipart form data and decodes the backend's transcription response.
    func transcribe(audioData: Data) async throws -> TranscriptionResponse {

        //Configure URL endpoint and method
        let url = URL(string: "\(APIConfig.baseURL)/transcribe/transcribe-audio")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        //We need boundaries again as we're working with multipart form-data
        let boundary = UUID().uuidString
        request.setValue(
            "multipart/form-data; boundary=\(boundary)",
            forHTTPHeaderField: "Content-Type"
        )

        var body = Data()

        //Same logic here, because its an audio file, we need to handle it appropiately and put all its
        //parts to the body of the request.
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append(
            "Content-Disposition: form-data; name=\"audio\"; filename=\"recording.m4a\"\r\n".data(using: .utf8)!
        )
        //The file that would be passed is m4A, which is part of the MIME content type mp4
        body.append("Content-Type: audio/mp4\r\n\r\n".data(using: .utf8)!)
        body.append(audioData)
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        //Put the completed multi-part form-data body in the request
        request.httpBody = body

        // The backend returns JSON containing the transcription result and status information.
        // The backend returns JSON containing the transcription result and status information.
        let (data, _) = try await URLSession.shared.data(for: request)

        //Same logic, return the struct that represents our transcription response
        return try JSONDecoder().decode(
            TranscriptionResponse.self,
            from: data
        )
    }
}