
import Foundation
import Alamofire

struct ApiError: Error, Codable {
    let message: String
    let statusCode: Int
    
    init(message: String, statusCode: Int = -1){
        self.message = message
        self.statusCode = statusCode
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.message = (try? container.decode(String.self)) ?? "An unknown error occurred."
        self.statusCode = -1
    }
    
    static func defaultError(error: Error) -> ApiError {
        return ApiError(message: error.localizedDescription, statusCode: -1)
    }
}
