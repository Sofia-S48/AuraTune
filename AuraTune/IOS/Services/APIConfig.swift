//Helper class just to not repeat the API link and port everytime for every service
import Foundation

// Centralizes the backend base URL so every iOS service uses the same API host and prefix.
struct APIConfig {
    // Replace this with your computer's local IP when testing connection on a physical iPhone.
    // Note the /api, remember we used prefixes for all our routers in main.py, so they're all under it
    static let baseURL = "http://127.0.0.1:8000/api"
}