import Foundation

struct WeatherResponse: Decodable {
    let temperature: Double
    let feelsLike: Double
    let humidity: Int
    let windSpeed: Double
    let weatherCode: Int
    let weatherDescription: String
    let timezone: String?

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

