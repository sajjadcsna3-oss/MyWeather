
import SwiftUI

final class AppCache: NSObject {
    static let shared = AppCache()
    private override init(){
        super.init()
    }
    
    var cities: [String]{
        get {
            return UserDefaults.standard.stringArray(forKey: Keys.AppCache.cities) ?? []
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.AppCache.cities)
        }
    }
    
    func removeCacheData(){
        if let domain = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: domain)
            UserDefaults.standard.synchronize()
        }
    }
}
