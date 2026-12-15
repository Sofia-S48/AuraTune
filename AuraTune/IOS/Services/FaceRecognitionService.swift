import Foundation

// Uploads a captured photo to AuraTune's backend, which forwards it to Face++ for expression analysis.
// Uploads a captured photo to AuraTune's backend, which forwards it to Face++ for expression analysis.
struct FaceRecognitionService {
    //It returns a FaceExpressionResponse object, which is a struct that contains the results of the face expression analysis request.
    func analyzeExpression(imageData: Data) async throws -> FaceExpressionResponse {

        //Define URL for API endpoint and corresponding method
        // This endpoint expects an image field in a multipart/form-data POST request.
        // This endpoint expects an image field in a multipart/form-data POST request.
        let url = URL(string: "\(APIConfig.baseURL)/face/analyze-expression")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        //Set the content type to multipart/form-data with a unique boundary, this is what our API expects for file uploads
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

        // Wait for the backend response before validating its HTTP status and decoding the result.
        // Wait for the backend response before validating its HTTP status and decoding the result.
        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        print("Face API status:", httpResponse.statusCode)

        let responseText = String(data: data, encoding: .utf8) ?? "Unable to read response"
        print("Face API response:", responseText)

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NSError(
                domain: "FaceRecognitionService",
                code: httpResponse.statusCode,
                userInfo: [NSLocalizedDescriptionKey: responseText]
            )
        }

        // Convert the backend JSON into the response model consumed by the ViewModel.
        // Convert the backend JSON into the response model consumed by the ViewModel.
        return try JSONDecoder().decode(
            FaceExpressionResponse.self,
            from: data
        )
        
    }
}
