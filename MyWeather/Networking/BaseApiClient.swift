
import Foundation
import Alamofire

protocol ApiClientProtocol {
    func request<T: Decodable>(_ convertible: URLRequestConvertible) async throws -> T
}

final class BaseApiClient: ApiClientProtocol {
    static let shared = BaseApiClient()
    private init(){}
    
    private let session: Session = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        return Session(configuration: config)
    }()
    
    func request<T: Decodable>(_ convertible: URLRequestConvertible) async throws -> T {
        do {
            let dataResponse = await session
                .request(convertible)
                .validate(statusCode: 200..<300)
                .serializingData()
                .response
            
            guard let httpResponse = dataResponse.response else {
                throw ApiError(message: "No HTTP response", statusCode: -1)
            }
            guard let data = dataResponse.data else {
                throw ApiError(message: "No response data", statusCode: httpResponse.statusCode)
            }
            let requestURL = dataResponse.request?.url?.absoluteString ?? "<Unknown URL>"
            logResponse(
                data: data,
                statusCode: httpResponse.statusCode,
                url: requestURL,
                isError: !(200..<300).contains(httpResponse.statusCode)
            )
            
            if !(200..<300).contains(httpResponse.statusCode){
                let serverMessage = extractErrorMessage(from: data) ?? "HTTP Error - Status Code: \(httpResponse.statusCode)"
                throw ApiError(message: serverMessage, statusCode: httpResponse.statusCode)
            }
            return try decodeResponse(data: data, response: httpResponse)
        } catch let error as ApiError {
            logError(error)
            throw error
        } catch {
            logError(error)
            throw ApiError.defaultError(error: error)
        }
    }

    private func extractErrorMessage(from data: Data) -> String? {
        if let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]{
            return jsonObject["message"] as? String ?? jsonObject["error"] as? String
        }
        return nil
    }
    
    private func decodeResponse<T: Decodable>(data: Data, response: HTTPURLResponse) throws -> T {
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch let decodingError as DecodingError {
            var keyPath: String = ""
            var underlyingMessage = ""
            switch decodingError {
            case .typeMismatch(let type, let context):
                keyPath = context.codingPath.map { $0.stringValue }.joined(separator: " -> ")
                underlyingMessage = "Expected type \(type) but found different type."
            case .valueNotFound(let type, let context):
                keyPath = context.codingPath.map { $0.stringValue }.joined(separator: " -> ")
                underlyingMessage = "Expected value of type \(type) not found."
            case .keyNotFound(let key, let context):
                keyPath = context.codingPath.map { $0.stringValue }.joined(separator: " -> ") + " -> \(key.stringValue)"
                underlyingMessage = "Missing key \(key.stringValue)"
            case .dataCorrupted(let context):
                keyPath = context.codingPath.map { $0.stringValue }.joined(separator: " -> ")
                underlyingMessage = "Data corrupted or invalid format."
            @unknown default:
                underlyingMessage = decodingError.localizedDescription
            }

            let message = "Decoding failed: \(underlyingMessage)" +
                          (keyPath.isEmpty ? "" : " (Key path: \(keyPath))")
            throw ApiError(message: message, statusCode: response.statusCode)
        } catch {
            throw ApiError(message: "Decoding failed: \(error.localizedDescription)", statusCode: response.statusCode)
        }
    }
    
    private func prettyJSONString(from data: Data) -> String {
        if let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []),
           let prettyData = try? JSONSerialization.data(withJSONObject: jsonObject, options: .prettyPrinted),
           let string = String(data: prettyData, encoding: .utf8){
            return string
        }
        return String(data: data, encoding: .utf8) ?? "<Non-JSON response>"
    }

    private func logResponse(data: Data, statusCode: Int, url: String, isError: Bool){
        let formattedJSON = prettyJSONString(from: data)
        let header = isError ? "❌ ERROR Response" : "✅ SUCCESS Response"
        print("""
        ===========================
        \(header)
        URL: \(url)
        Status: \(statusCode)
        Response:
        \(formattedJSON)
        ===========================
        """)
    }
    
    private func logError(_ error: Error){
        print("""
        ===========================
        ⚠️ Thrown Error:
        \(error.localizedDescription)
        ===========================
        """)
    }
}
