import Foundation
import AuthenticationServices
import CryptoKit
import Security
import UIKit

// Manages Spotify's browser-based authorization flow and exchanges the returned code for tokens.
// The shared instance is used by the playlist screen when the user chooses Spotify export.
// Manages Spotify's browser-based authorization flow and exchanges the returned code for tokens.
// The shared instance is used by the playlist screen when the user chooses Spotify export.
class SpotifyAuthManager: NSObject,
                          ASWebAuthenticationPresentationContextProviding {

    // Singleton keeps one authentication session and its temporary PKCE/state values.
    // Singleton keeps one authentication session and its temporary PKCE/state values.
    static let shared = SpotifyAuthManager()

    private let clientID = "31b6c23b223c4346abfe06303f46e2e4"
    private let redirectURI = "auratune-login://callback"

    // Requests permission to create public and private playlists for the signed-in user.
    // Requests permission to create public and private playlists for the signed-in user.
    private let scopes = [
        "playlist-modify-public",
        "playlist-modify-private"
    ]

    // PKCE verifier and OAuth state are generated for each login attempt and checked on callback.
    // PKCE verifier and OAuth state are generated for each login attempt and checked on callback.
    private var verifier = ""
    private var state = ""

    private var authSession: ASWebAuthenticationSession?

    // Tokens returned by Spotify; the access token is passed to SpotifyService for API requests.
    // Tokens returned by Spotify; the access token is passed to SpotifyService for API requests.
    private(set) var accessToken: String?
    private(set) var refreshToken: String?

    private override init() {
        super.init()
    }

    // MARK: - Start Spotify Login

    // Starts Spotify authorization, validates the callback, then exchanges its code for an access token.
    // Starts Spotify authorization, validates the callback, then exchanges its code for an access token.
    func login(completion: @escaping (Result<String, Error>) -> Void) {

        do {
            // PKCE protects the authorization-code exchange without embedding a client secret in the app.
            // PKCE protects the authorization-code exchange without embedding a client secret in the app.
            verifier = try generateCodeVerifier()
            state = UUID().uuidString

            let challenge = generateCodeChallenge(from: verifier)

            var components = URLComponents(
                string: "https://accounts.spotify.com/authorize"
            )!

            components.queryItems = [
                URLQueryItem(name: "client_id", value: clientID),
                URLQueryItem(name: "response_type", value: "code"),
                URLQueryItem(name: "redirect_uri", value: redirectURI),
                URLQueryItem(name: "scope", value: scopes.joined(separator: " ")),
                URLQueryItem(name: "code_challenge_method", value: "S256"),
                URLQueryItem(name: "code_challenge", value: challenge),
                URLQueryItem(name: "state", value: state)
            ]

            guard let authURL = components.url else {
                throw SpotifyAuthError.invalidURL
            }

            authSession = ASWebAuthenticationSession(
                url: authURL,
                callbackURLScheme: "auratune-login"
            ) { [weak self] callbackURL, error in

                guard let self = self else { return }

                if let error = error {
                    completion(.failure(error))
                    return
                }

                // Accept the callback only when its state matches this login attempt.
                // Accept the callback only when its state matches this login attempt.
                guard
                    let callbackURL = callbackURL,
                    let callbackComponents = URLComponents(
                        url: callbackURL,
                        resolvingAgainstBaseURL: false
                    ),
                    let returnedState = callbackComponents.queryItems?
                        .first(where: { $0.name == "state" })?.value,
                    returnedState == self.state
                else {
                    completion(.failure(SpotifyAuthError.invalidState))
                    return
                }

                if let errorDescription = callbackComponents.queryItems?
                    .first(where: { $0.name == "error" })?.value {
                    completion(.failure(
                        SpotifyAuthError.authorizationFailed(errorDescription)
                    ))
                    return
                }

                guard let code = callbackComponents.queryItems?
                    .first(where: { $0.name == "code" })?.value else {
                    completion(.failure(SpotifyAuthError.missingCode))
                    return
                }

                self.exchangeCodeForToken(code: code, completion: completion)
            }

            authSession?.presentationContextProvider = self
            authSession?.prefersEphemeralWebBrowserSession = false

            guard authSession?.start() == true else {
                throw SpotifyAuthError.sessionFailed
            }

        } catch {
            completion(.failure(error))
        }
    }

    // MARK: - Generate PKCE Verifier

    // Creates a cryptographically random verifier required by Spotify's PKCE authorization flow.
    // Creates a cryptographically random verifier required by Spotify's PKCE authorization flow.
    private func generateCodeVerifier() throws -> String {

        var bytes = [UInt8](repeating: 0, count: 32)

        let status = SecRandomCopyBytes(
            kSecRandomDefault,
            bytes.count,
            &bytes
        )

        guard status == errSecSuccess else {
            throw SpotifyAuthError.randomGenerationFailed
        }

        return Data(bytes).base64URLEncodedString()
    }

    // MARK: - Generate PKCE Challenge

    // Hashes the verifier with SHA-256 and URL-safe Base64-encodes it for the authorization request.
    // Hashes the verifier with SHA-256 and URL-safe Base64-encodes it for the authorization request.
    private func generateCodeChallenge(from verifier: String) -> String {

        let data = Data(verifier.utf8)
        let hash = SHA256.hash(data: data)

        return Data(hash).base64URLEncodedString()
    }

    // MARK: - Exchange Authorization Code

    // Sends the authorization code and original verifier to Spotify's token endpoint.
    // Stores the returned tokens and reports the access token to the login completion handler.
    // Sends the authorization code and original verifier to Spotify's token endpoint.
    // Stores the returned tokens and reports the access token to the login completion handler.
    private func exchangeCodeForToken(
        code: String,
        completion: @escaping (Result<String, Error>) -> Void
    ) {

        let url = URL(string: "https://accounts.spotify.com/api/token")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(
            "application/x-www-form-urlencoded",
            forHTTPHeaderField: "Content-Type"
        )

        var components = URLComponents()
        components.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "grant_type", value: "authorization_code"),
            URLQueryItem(name: "code", value: code),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "code_verifier", value: verifier)
        ]

        request.httpBody = components.percentEncodedQuery?
            .data(using: .utf8)

        URLSession.shared.dataTask(with: request) {
            [weak self] data, response, error in

            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }

            guard
                let httpResponse = response as? HTTPURLResponse,
                httpResponse.statusCode == 200,
                let data = data
            else {
                DispatchQueue.main.async {
                    completion(.failure(SpotifyAuthError.tokenRequestFailed))
                }
                return
            }

            do {
                let token = try JSONDecoder().decode(
                    SpotifyTokenResponse.self,
                    from: data
                )

                self?.accessToken = token.access_token
                self?.refreshToken = token.refresh_token

                DispatchQueue.main.async {
                    completion(.success(token.access_token))
                }

            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }

        }.resume()
    }

    // MARK: - Presentation Context

    // Supplies the active app window that AuthenticationServices uses to present the login sheet.
    // Supplies the active app window that AuthenticationServices uses to present the login sheet.
    func presentationAnchor(
        for session: ASWebAuthenticationSession
    ) -> ASPresentationAnchor {

        let scenes = UIApplication.shared.connectedScenes
        let windowScene = scenes.first as? UIWindowScene

        return windowScene?.windows.first(where: { $0.isKeyWindow })
            ?? ASPresentationAnchor()
    }
}

// MARK: - Token Response

// Decodes the token fields returned by Spotify's authorization endpoint.
// Decodes the token fields returned by Spotify's authorization endpoint.
struct SpotifyTokenResponse: Decodable {
    let access_token: String
    let token_type: String
    let expires_in: Int
    let refresh_token: String?
    let scope: String
}

// MARK: - Errors

// Describes failures that can occur while building, presenting, or completing Spotify login.
// Describes failures that can occur while building, presenting, or completing Spotify login.
enum SpotifyAuthError: Error {
    case invalidURL
    case invalidState
    case missingCode
    case authorizationFailed(String)
    case sessionFailed
    case randomGenerationFailed
    case tokenRequestFailed
}

// MARK: - Base64 URL Encoding

// Converts standard Base64 output into the URL-safe format required by PKCE.
// Converts standard Base64 output into the URL-safe format required by PKCE.
extension Data {

    func base64URLEncodedString() -> String {

        return self.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}

