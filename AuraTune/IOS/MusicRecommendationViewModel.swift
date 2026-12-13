//
//  MusicRecommendationViewModel.swift
//  AuraTune
//
//  Created by sofia Saldumbide on 2026-12-03.
//

import Foundation

@MainActor
class MusicRecommendationViewModel {
    
    // MARK: - Services
    
    private let weatherService = WeatherService()
    private let deezerService = DeezerService()
    private let geminiService = GeminiService()
    private let faceRecognitionService = FaceRecognitionService()
    private let transcriptionService = TranscriptionService()
    
    
    // MARK: - Recommendation Data
    
    var weather: WeatherResponse?
    var emotion: String?
    var transcript: String?
    var recommendedSongs: [RecommendedSong] = []
    var deezerSongs: [Song] = []
    
    // MARK: - Loading and Error State
    
    var isLoading = false
    var errorMessage: String?
    
    //    weather Function
    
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
    
    //    Face function
    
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
    
    //    Transcribe audio function
    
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

//@MainActor
//class MusicRecommendationViewModel: ObservableObject {
//
//    @Published var faceResponse: FaceExpressionResponse?
//    @Published var transcriptionResponse: TranscriptionResponse?
//    @Published var weatherResponse: WeatherResponse?
//
//    @Published var songs: [RecommendedSong] = []
//
//    private let geminiService = GeminiService()
//
//    func generatePlaylist() async throws {
//
//        guard
//            let face = faceResponse?.faces?.first,
//            let transcript = transcriptionResponse?.transcript,
//            let weather = weatherResponse
//        else {
//            return
//        }
//
//        let request = GeminiRequest(
//            transcript: transcript,
//            emotion: face.dominantEmotion,
//            weather: weather.weather
//        )
//
//        let response = try await geminiService
//            .generateSongs(request: request)
//
//        songs = response.data?.songs ?? []
//    }
//}
