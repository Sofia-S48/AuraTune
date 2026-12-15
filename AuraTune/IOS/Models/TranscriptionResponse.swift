//This one is simpler as it would only hold the transcript if successfull
//and a message if not. No sub-structs are needed as the response from the API call to AssemblyAI is simple
// Represents the backend response from audio transcription.
// The transcript is optional because a failed request may return only an explanatory message.
struct TranscriptionResponse: Codable {
    let success: Bool
    let transcript: String?
    let message: String?
}
