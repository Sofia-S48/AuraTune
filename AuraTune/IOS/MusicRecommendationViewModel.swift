//
//  MusicRecommendationViewModel.swift
//  AuraTune
//
//  Created by sofia Saldumbide on 2026-12-03.
//

import Foundation
// The MusicRecommendationViewModel acts as the central coordinator
// between the user interface and the application's API services.
// It manages the data collected from weather, facial expression analysis,
// voice transcription, Gemini recommendations, and Deezer music searches.
// It also stores loading states and error messages for the UI.

@MainActor
class MusicRecommendationViewModel {
// MARK: - Services
// Instances of the service classes responsible for communicating
// with the application's external APIs and backend endpoints.
    
    // Each service isolates one API integration from the UI and recommendation workflow.
    // Each service isolates one API integration from the UI and recommendation workflow.
    private let weatherService = WeatherService()
    private let deezerService = DeezerService()
    private let geminiService = GeminiService()
    private let faceRecognitionService = FaceRecognitionService()
    private let transcriptionService = TranscriptionService()
    
    
// MARK: - Recommendation Data
// Stores the information collected during the recommendation process,
// including the weather conditions, detected emotion, voice transcript,
// Gemini recommendations, and matching Deezer tracks.
    
    // Optional because each value becomes available only after its corresponding request succeeds.
    // Optional because each value becomes available only after its corresponding request succeeds.
    var weather: WeatherResponse?
    var emotion: String?
    var transcript: String?
    var recommendedSongs: [RecommendedSong] = []
    var deezerSongs: [Song] = []
    
// MARK: - Loading and Error State
// Tracks whether an asynchronous operation is currently running
// and stores error messages that can be displayed by the view controllers.
    
    var isLoading = false
    var errorMessage: String?
    
// Requests weather information using the user's latitude and longitude.
// The WeatherService communicates with the backend or weather API
// and returns the current weather conditions.
// The result is stored in the weather property.
    
    func fetchWeather(latitude: Double, longitude: Double) async {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        do {
            weather = try await weatherService.getWeather(
                latitude: latitude,
                longitude: longitude
            )
        } catch {
            errorMessage = "Could not retrieve weather: \(error.localizedDescription)"
        }
    }
    
// Sends the captured image data to the facial recognition service.
// If the API successfully detects an emotion, the dominant emotion
// is stored in the emotion property.
// Otherwise, an error message is saved.
    
    func analyzeFace(imageData: Data) async {
        errorMessage = nil
        
        do {
            let response = try await faceRecognitionService.analyzeExpression(
                imageData: imageData
            )
            
            if response.success {
                emotion = response.dominantEmotion
            } else {
                errorMessage = response.message ?? "Could not detect an emotion."
            }
        } catch {
            errorMessage = "Face analysis failed: \(error.localizedDescription)"
        }
    }
    
// Sends the recorded audio data to the transcription service.
// If transcription succeeds, the returned text is stored in the
// transcript property so it can be used when generating recommendations.
    
    func transcribeAudio(audioData: Data) async {
        errorMessage = nil
        
        do {
            let response = try await transcriptionService.transcribe(
                audioData: audioData
            )
            
            if response.success {
                transcript = response.transcript
            } else {
                errorMessage = response.message ?? "Could not transcribe audio."
            }
        } catch {
            errorMessage = "Transcription failed: \(error.localizedDescription)"
        }
    }
    
    //    Gemini function

// Uses Gemini to generate personalized song recommendations.
// Before making the request, verifies that voice transcription,
// weather information, and the detected emotion are available.
// These three inputs are combined into a GeminiRequest.
// The returned recommendations are stored in recommendedSongs.
    
    
    // Requires all three personalization inputs before asking the backend to call Gemini.
    // Requires all three personalization inputs before asking the backend to call Gemini.
    func generateRecommendations() async {
        
        guard let transcript = transcript, !transcript.isEmpty else {
            errorMessage = "Please provide voice input first."
            return
        }
        
        guard let weather = weather else {
            errorMessage = "Weather information is missing."
            return
        }
        
        guard let emotion = emotion, !emotion.isEmpty else {
            errorMessage = "Please detect an emotion first."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        let requestBody = GeminiRequest(
            transcript: transcript,
            weather: weather.weatherDescription,
            emotion: emotion
        )
        
        do {
            let response = try await geminiService.generateSongs(
                requestBody: requestBody
            )
            
            if response.success, let songs = response.data?.songs {
                recommendedSongs = songs
            } else {
                errorMessage = response.message ?? "Could not generate recommendations."
            }
            
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    
    
    //    Deezer function

// Searches Deezer for tracks matching the provided query.
// The DeezerService performs the API request and returns the matching
// tracks, which are stored in the deezerSongs property.
    
    // Performs one Deezer search and stores its results; the playlist flow uses the first match.
    // Performs one Deezer search and stores its results; the playlist flow uses the first match.
    func searchDeezerTracks(query: String) async {
        errorMessage = nil
        
        do {
            let response = try await deezerService.searchTracks(query: query)
            deezerSongs = response.tracks
        } catch {
            errorMessage = "Deezer search failed: \(error.localizedDescription)"
        }
    }
    
    //    main workflow function

// Main workflow method that performs the recommendation process
// from beginning to end.
// It retrieves weather information, analyzes the facial expression,
// transcribes the user's voice input, generates recommendations
// with Gemini, and searches Deezer for matching tracks.
// The process stops if one of the required operations fails.    
    // Full orchestration method: runs all collection and matching stages from supplied raw inputs.
    // The current screen-based flow instead collects inputs on earlier screens and calls generatePlaylist().
    // Full orchestration method: runs all collection and matching stages from supplied raw inputs.
    // The screen-based flow instead collects inputs on earlier screens and calls generatePlaylist().
    func createRecommendations(
        latitude: Double,
        longitude: Double,
        imageData: Data,
        audioData: Data
    ) async {
        
        errorMessage = nil
        recommendedSongs = []
        deezerSongs = []
        
        // 1. Fetch weather
        await fetchWeather(latitude: latitude, longitude: longitude)
        
        guard errorMessage == nil else { return }
        
        // 2. Analyze facial expression
        await analyzeFace(imageData: imageData)
        
        guard errorMessage == nil else { return }
        
        // 3. Transcribe audio
        await transcribeAudio(audioData: audioData)
        
        guard errorMessage == nil else { return }
        
        // 4. Generate recommendations with Gemini
        await generateRecommendations()
        
        guard errorMessage == nil else { return }
        
        // 5. Search for each recommended song on Deezer
        var matchedSongs: [Song] = []
        
        for recommendation in recommendedSongs {
            
            let query = "\(recommendation.artist) \(recommendation.title)"
            
            await searchDeezerTracks(query: query)
            
            guard errorMessage == nil else { return }
            
            if let song = deezerSongs.first,
               !matchedSongs.contains(where: { $0.deezerID == song.deezerID }) {
                
                matchedSongs.append(song)
            }
        }
        
        deezerSongs = matchedSongs
        
        if deezerSongs.isEmpty {
            errorMessage = "No matching songs were found on Deezer."
        }
    }
    
    //    playlist generate function
    
    
// Generates the final playlist using the information already collected
// by the ViewModel.
// First requests song recommendations from Gemini.
// Then searches Deezer for each recommended song and collects
// matching results, avoiding duplicate tracks.
// The final matching songs are stored in deezerSongs.    
    // Uses the already-collected transcript, weather, and emotion; it does not capture them again.
    // It asks Gemini for recommendations, searches Deezer for each one, and saves unique matches.
    // Uses the already-collected transcript, weather, and emotion; it does not capture them again.
    // It asks Gemini for recommendations, searches Deezer for each one, and saves unique matches.
    func generatePlaylist() async {
        
        errorMessage = nil
        deezerSongs = []
        recommendedSongs = []
        
        isLoading = true
        defer { isLoading = false }
        
        // 1. Generate recommendations with Gemini
        await generateRecommendations()
        
        guard errorMessage == nil else { return }
        
        // 2. Search for each recommended song on Deezer
        var matchedSongs: [Song] = []
        
        for recommendation in recommendedSongs {
            
            let query = "\(recommendation.artist) \(recommendation.title)"
            
            do {
                let response = try await deezerService.searchTracks(query: query)
                
                if let song = response.tracks.first,
                   !matchedSongs.contains(where: {
                       $0.deezerID == song.deezerID
                   }) {
                    matchedSongs.append(song)
                }
                
            } catch {
                errorMessage = "Deezer search failed: \(error.localizedDescription)"
                return
            }
        }
        
        // 3. Save the final playlist
        deezerSongs = matchedSongs
        
        if deezerSongs.isEmpty {
            errorMessage = "No matching songs were found on Deezer."
        }
    }
}

