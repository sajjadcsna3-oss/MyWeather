
import Foundation

struct Forecast: Codable {
    let cod: String
    let message: Int
    let cnt: Int
    let list: [ForecastItem]
    let city: ForecastCity
}

struct ForecastItem: Codable, Identifiable {
    var id: Int { dt }
    let dt: Int
    let main: ForecastMain
    let weather: [WeatherCondition]
    let clouds: ForecastClouds
    let wind: ForecastWind
    let date: String
    let pop : Int?
    
    enum CodingKeys: String, CodingKey {
        case dt, main, weather, clouds, wind, pop
        case date = "dt_txt"
    }
}

struct ForecastMain: Codable {
    let temp: Double
    let feelsLike: Double
    let tempMin: Double
    let tempMax: Double
    let pressure: Int
    let humidity: Int
    
    enum CodingKeys: String, CodingKey {
        case temp
        case feelsLike = "feels_like"
        case tempMin = "temp_min"
        case tempMax = "temp_max"
        case pressure, humidity
    }
}

struct WeatherCondition: Codable {
    let id: Int
    let main: String
    let description: String
    let icon: String
}

struct ForecastClouds: Codable {
    let all: Int
}

struct ForecastWind: Codable {
    let speed: Double
    let deg: Int
}

struct ForecastCity: Codable {
    let id: Int
    let name: String
    let coord: ForecastCoord
    let country: String
    let population: Int?
    let timezone: Int
    let sunrise: Int
    let sunset: Int
}

struct ForecastCoord: Codable {
    let lat: Double
    let lon: Double
}
