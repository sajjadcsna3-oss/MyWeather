
import Foundation

struct WeatherParams: Encodable {
    let q: String
    let appid: String
    let units: String?
    
    init(q: String, appid: String, units: String? = "metric"){
        self.q = q
        self.appid = appid
        self.units = units
    }
}
