
import Foundation

struct AppConstants {

    enum HttpHeaderField: String {
        case contentType = "Content-Type"
        case acceptType = "Accept"
        case authorization = "Authorization"
    }

    enum ContentType: String {
        case json = "application/json"
        case encodedURL = "application/x-www-form-urlencoded"
    }

    /// Safe environment reader (no force unwraps)
    static var environment: AppEnvironment {

        // 1) infoDictionary safe
        guard let info = Bundle.main.infoDictionary else {
            #if DEBUG
            print("⚠️ infoDictionary is nil. Falling back to .development")
            #endif
            return .development
        }

        // 2) Config safe (آپ کے project میں key شاید exist نہیں)
        let configValue = (info["Config"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)

        // اگر Config موجود نہیں تو default development
        guard let configValue, !configValue.isEmpty else {
            #if DEBUG
            print("⚠️ Info.plist key 'Config' missing. Falling back to .development")
            #endif
            return .development
        }

        // آپ کے پرانے logic میں "YES" production تھا
        if configValue.uppercased() == "YES" || configValue.lowercased() == "production" {
            return .production
        } else if configValue.lowercased() == "staging" {
            return .staging
        } else {
            return .development
        }
    }

    struct URLs {
        static var baseURL: String {
            // ابھی تینوں same ہیں، مگر structure correct ہے
            switch AppConstants.environment {
            case .development:
                return "https://api.openweathermap.org/data/2.5/"
            case .production:
                return "https://api.openweathermap.org/data/2.5/"
            case .staging:
                return "https://api.openweathermap.org/data/2.5/"
            }
        }
    }
}
