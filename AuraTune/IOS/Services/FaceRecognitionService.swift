import Foundation

struct FaceRecognitionService {
    //It returns a FaceExpressionResponse object, which is a struct that contains the results of the face expression analysis request.
    func analyzeExpression(imageData: Data) async throws -> FaceExpressionResponse {

        //Define URL for API endpoint and corresponding method
        let url = URL(string: "\(APIConfig.baseURL)/face/analyze-expression")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        //Set the content type to multipart/form-data with a unique boundary, this is what out API expects for file uploads
        let boundary = UUID().uuidString
        request.setValue(
            "multipart/form-data; boundary=\(boundary)",
            forHTTPHeaderField: "Content-Type"
        )

        var body = Data()

        //It looks very complex, but its simply the way to format the request body for a multipart/form-data request, 
        // which is what our API expects for file uploads, as we're working with an uploaded image
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append(
            "Content-Disposition: form-data; name=\"image\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!
        )
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        let (data, _) = try await URLSession.shared.data(for: request)

        //Because of the codable, we can easily decode the JSON response into a FaceExpressionResponse object
        //This is what will be used in the SwiftUI and then added as an attribute to our helper MusicRecommendationViewModel.swift
        return try JSONDecoder().decode(
            FaceExpressionResponse.self,
            from: data
        )
    }
}