
import Foundation
import Alamofire

protocol WeatherInteractorDelegate {
    func loadWeather(_ params: Parameters) async throws -> Weather
    func loadForecast(_ params: Parameters) async throws -> Forecast
    func loadOneCall(_ params: Parameters) async throws -> OneCall
}

final class WeatherInteractor: WeatherInteractorDelegate {
    private let service: WeatherServiceDelegate

    init(service: WeatherServiceDelegate) {
        self.service = service
    }

    func loadWeather(_ params: Parameters) async throws -> Weather {
        try await service.loadWeather(params)
    }

    func loadForecast(_ params: Parameters) async throws -> Forecast {
        try await service.loadForecast(params)
    }

    func loadOneCall(_ params: Parameters) async throws -> OneCall {
        try await service.loadOneCall(params)
    }
}
