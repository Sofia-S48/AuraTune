import Foundation

// Represents the current-weather data returned by the AuraTune backend.
// Decodable maps the JSON response into this Swift structure.
struct WeatherResponse: Decodable {
    // Current air temperature in the location's local units (Celsius from the backend).
    let temperature: Double
    // Apparent temperature, which describes how warm or cold it feels.
    let feelsLike: Double
    // Current relative humidity percentage.
    let humidity: Int
    // Current wind speed returned by Open-Meteo.
    let windSpeed: Double
    // Numeric weather condition code supplied by Open-Meteo.
    let weatherCode: Int
    // Readable description created from the numeric weather code.
    let weatherDescription: String
    // Optional timezone identifier returned by the weather provider.
    let timezone: String?

    // Connects Swift camelCase property names to the backend's snake_case JSON keys.
    enum CodingKeys: String, CodingKey {
        case temperature
        case feelsLike = "feels_like"
        case humidity
        case windSpeed = "wind_speed"
        case weatherCode = "weather_code"
        case weatherDescription = "weather_description"
        case timezone
    }
}

