
import Foundation
import SwiftUI
import Combine

@MainActor
final class HomePresenter: ObservableObject {
    @Published var cities: [String] = []
    @Published var selectedCityIndex: Int = 0
    @Published var cityWeathers: [CityWeatherViewModel] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    private let interactor: WeatherInteractorDelegate
    
    init(interactor: WeatherInteractorDelegate){
        self.interactor = interactor
    }

    struct CityWeatherViewModel: Identifiable {
        let id = UUID()
        let city: String
        let temperature: String
        let condition: String
        let high: String
        let low: String
        let iconName: String
        let hourly: [HourlyViewModel]
        let daily: [DailyViewModel]
        let timezone: Int
        let windSpeed: Double
        let humidity: Int
        let rain: Int
        let date: String
        let isCurrentLocation: Bool
    }

    struct HourlyViewModel: Identifiable {
        let id = UUID()
        let hourLabel: String
        let temp: String
        let iconName: String
    }

    struct DailyViewModel: Identifiable {
        let id = UUID()
        let dayLabel: String
        let min: String
        let max: String
        let iconName: String
    }

    func addCity(_ city: String) async {
        let normalized = city.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return }
        guard !cities.contains(where: { $0.caseInsensitiveCompare(normalized) == .orderedSame }) else { return }
        cities.append(normalized)
        await loadAndCacheWeatherForCity(normalized)
    }

    func loadAllSavedCities() async {
        guard !cities.isEmpty else { return }
        isLoading = true
        cityWeathers = []
        for (index, city) in cities.enumerated(){
            let isCurrentLocation = (index == 0)
            await loadAndCacheWeatherForCity(city, isCurrentLocation: isCurrentLocation)
        }
        isLoading = false
    }

    func loadAndCacheWeatherForCity(_ cityName: String, isCurrentLocation: Bool = false) async {
        isLoading = true
        errorMessage = nil
        let apiKey = SecretsManager.shared.credentials?.appid ?? ""
        let params = ["q": cityName, "appid": apiKey, "units": "metric"]
        do {
            let current: Weather = try await interactor.loadWeather(params)
            let forecast: Forecast = try await interactor.loadForecast(params)
            let vm = mapToCityWeatherVM(city: cityName, current: current, forecast: forecast, isCurrentLocation: isCurrentLocation)
            if let idx = cityWeathers.firstIndex(where: { $0.city.caseInsensitiveCompare(cityName) == .orderedSame }){
                cityWeathers[idx] = vm
            } else {
                cityWeathers.append(vm)
            }
        }  catch {
            errorMessage = error.localizedDescription
            print("❌ HomePresenter error:", error)
        }
        isLoading = false
    }

    func refreshSelectedCity() async {
        guard cities.indices.contains(selectedCityIndex) else { return }
        await loadAndCacheWeatherForCity(cities[selectedCityIndex])
    }

    private func mapToCityWeatherVM(city: String, current: Weather, forecast: Forecast, isCurrentLocation: Bool) -> CityWeatherViewModel {
        let hourlyVMs = forecast.list.prefix(8).map { item in
            let date = Date(timeIntervalSince1970: TimeInterval(item.dt))
            return HourlyViewModel(
                hourLabel: hourLabel(for: date),
                temp: "\(Int(item.main.temp))°",
                iconName: mapIconCodeToSFSymbol(item.weather.first?.icon ?? "")
            )
        }

        let grouped = Dictionary(grouping: forecast.list){ item in
            calendarStartOfDay(for: Date(timeIntervalSince1970: TimeInterval(item.dt)))
        }
        let sortedDays = grouped.keys.sorted()
        let today = calendarStartOfDay(for: Date())
        var orderedDays: [Date] = []
        if let todayGroup = sortedDays.first(where: { calendarStartOfDay(for: $0) == today }){
            orderedDays.append(todayGroup)
        }
        for day in sortedDays {
            if calendarStartOfDay(for: day) != today {
                orderedDays.append(day)
            }
        }
        let dailyVMs = orderedDays.prefix(5).map { day in
            let items = grouped[day] ?? []
            let minTemp = items.map { $0.main.tempMin }.min() ?? 0
            let maxTemp = items.map { $0.main.tempMax }.max() ?? 0
            let icon = items.first?.weather.first?.icon ?? ""
            return DailyViewModel(
                dayLabel: dayLabel(for: day),
                min: "\(Int(minTemp))°",
                max: "\(Int(maxTemp))°",
                iconName: mapIconCodeToSFSymbol(icon)
            )
        }

        let headerTemp = "\(Int(current.main.temp))°"
        let headerCondition = current.weather.first?.description.capitalized
            ?? forecast.list.first?.weather.first?.description.capitalized
            ?? "—"
        let headerIcon = mapIconCodeToSFSymbol(
            current.weather.first?.icon ?? (forecast.list.first?.weather.first?.icon ?? "")
        )
        let low = current.main.temp_min.map { "\(Int($0))°" }
            ?? "\(Int(forecast.list.first?.main.tempMin ?? 0))°"
        let high = current.main.temp_max.map { "\(Int($0))°" }
            ?? "\(Int(forecast.list.first?.main.tempMax ?? 0))°"
        
        let rain = Int(forecast.list.first?.pop ?? 0 * 100)
        let date = formattedCityDate(from: forecast.list.first?.date ?? "", timeZoneSeconds: forecast.city.timezone)
        let windSpeed = current.wind?.speed ?? 0 * 2.237
        let humidity = current.main.humidity
        
        return CityWeatherViewModel(
            city: city,
            temperature: headerTemp,
            condition: headerCondition,
            high: high,
            low: low,
            iconName: headerIcon,
            hourly: Array(hourlyVMs),
            daily: Array(dailyVMs),
            timezone: forecast.city.timezone,
            windSpeed: windSpeed,
            humidity: humidity,
            rain: rain,
            date: date,
            isCurrentLocation: isCurrentLocation
        )
    }

    private func hourLabel(for date: Date) -> String {
        let df = DateFormatter()
        df.dateFormat = "ha"
        return df.string(from: date)
    }

    private func dayLabel(for date: Date) -> String {
        let df = DateFormatter()
        df.dateFormat = "EEE"
        return df.string(from: date)
    }
    
    func formattedCityDate(from date: String, timeZoneSeconds: Int) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        guard let date = inputFormatter.date(from: date) else {
            return date
        }
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "EEE, MMM d"
        outputFormatter.timeZone = TimeZone(secondsFromGMT: timeZoneSeconds)
        return outputFormatter.string(from: date)
    }

    private func calendarStartOfDay(for date: Date) -> Date {
        Calendar.current.startOfDay(for: date)
    }

    private func mapIconCodeToSFSymbol(_ code: String) -> String {
        switch code {
        case "01d": return "sun.max.fill"
        case "01n": return "moon.fill"
        case "02d": return "cloud.sun.fill"
        case "02n": return "cloud.moon.fill"
        case "03d", "03n": return "cloud.fill"
        case "09d", "09n": return "cloud.drizzle.fill"
        case "10d", "10n": return "cloud.rain.fill"
        case "11d", "11n": return "cloud.bolt.rain.fill"
        case "13d", "13n": return "snow"
        case "50d", "50n": return "cloud.fog.fill"
        default: return "cloud.fill"
        }
    }
}
