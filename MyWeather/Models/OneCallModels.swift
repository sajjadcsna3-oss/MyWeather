import Foundation

struct OneCall: Codable {
    let lat: Double
    let lon: Double
    let timezone: String?
    let timezoneOffset: Int?

    enum CodingKeys: String, CodingKey {
        case lat
        case lon
        case timezone
        case timezoneOffset = "timezone_offset"
    }
}

struct OneCallCurrent: Codable {
    let dt: Int
    let sunrise: Int?
    let sunset: Int?
    let temp: Double
    let feelsLike: Double
    let pressure: Int?
    let humidity: Int
    let windSpeed: Double?
    let windDeg: Int?
    let weather: [WeatherCondition]
    
    enum CodingKeys: String, CodingKey {
        case dt, sunrise, sunset, temp, pressure, humidity, weather
        case feelsLike = "feels_like"
        case windSpeed = "wind_speed"
        case windDeg = "wind_deg"
    }
}

struct OneCallHourly: Codable, Identifiable {
    var id: Int { dt }
    let dt: Int
    let temp: Double
    let feelsLike: Double?
    let pressure: Int?
    let humidity: Int?
    let windSpeed: Double?
    let weather: [WeatherCondition]
    let pop: Double?
    
    enum CodingKeys: String, CodingKey {
        case dt, temp, pressure, humidity, weather, pop
        case feelsLike = "feels_like"
        case windSpeed = "wind_speed"
    }
}

struct OneCallDaily: Codable, Identifiable {
    var id: Int { dt }
    let dt: Int
    let sunrise: Int?
    let sunset: Int?
    let temp: DailyTemperature
    let feelsLike: DailyFeelsLike?
    let pressure: Int?
    let humidity: Int?
    let weather: [WeatherCondition]
    let pop: Double?
    let uvi: Double?
}

struct DailyTemperature: Codable {
    let day: Double
    let min: Double
    let max: Double
    let night: Double
    let eve: Double
    let morn: Double
}

struct DailyFeelsLike: Codable {
    let day: Double
    let night: Double
    let eve: Double
    let morn: Double
}
