
import Foundation
import Alamofire

enum ApiRouter: URLRequestConvertible {
    
    case loadWeather(_ params: Parameters)
    case loadForecast(_ params: Parameters)
    case loadOneCall(_ params: Parameters)

    func asURLRequest() throws -> URLRequest {

        let baseURL = AppConstants.URLs.baseURL
        let urlString = baseURL + path
        
        guard let url = URL(string: urlString) else {
            fatalError("Invalid URL")
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue

        request.setValue(
            AppConstants.ContentType.json.rawValue,
            forHTTPHeaderField: AppConstants.HttpHeaderField.contentType.rawValue
        )

        request.setValue(
            AppConstants.ContentType.json.rawValue,
            forHTTPHeaderField: AppConstants.HttpHeaderField.acceptType.rawValue
        )

        return request
    }

    var path: String {
        switch self {

        case .loadWeather(let params):
            return "weather?" + params.queryString

        case .loadForecast(let params):
            return "forecast?" + params.queryString

        case .loadOneCall(let params):
            return "onecall?" + params.queryString
        }
    }

    private var method: HTTPMethod {
        return .get
    }
}
