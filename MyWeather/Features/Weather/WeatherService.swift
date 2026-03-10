
import Foundation
import Alamofire

protocol WeatherServiceDelegate: AnyObject {
    func loadWeather(_ params: Parameters) async throws -> Weather
    func loadForecast(_ params: Parameters) async throws -> Forecast
    func loadOneCall(_ params: Parameters) async throws -> OneCall
}

final class WeatherService: WeatherServiceDelegate {
    static let shared = WeatherService()

    private init(service: ApiClientProtocol = BaseApiClient.shared) {
        self.service = service
    }

    private var service: ApiClientProtocol

    public func overrideService(_ service: ApiClientProtocol) {
        self.service = service
    }

    func loadWeather(_ params: Parameters) async throws -> Weather {
        return try await service.request(ApiRouter.loadWeather(params))
    }

    func loadForecast(_ params: Parameters) async throws -> Forecast {
        return try await service.request(ApiRouter.loadForecast(params))
    }

    func loadOneCall(_ params: Parameters) async throws -> OneCall {
        return try await service.request(ApiRouter.loadOneCall(params))
    }
}
