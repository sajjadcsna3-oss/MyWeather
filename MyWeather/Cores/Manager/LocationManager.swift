
import CoreLocation
import Combine

@MainActor
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let shared = LocationManager()
    private let manager = CLLocationManager()
    
    @Published var userCity: String?
    @Published var userLocation: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined

    override init(){
        super.init()
        manager.delegate = self
    }

    func requestLocationAccess(){
        manager.requestWhenInUseAuthorization()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager){
        authorizationStatus = manager.authorizationStatus
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]){
        guard let location = locations.first else { return }
        self.userLocation = location
        fetchCity(from: location)
    }

    private func fetchCity(from location: CLLocation){
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location){[weak self] places, _ in
            guard let self = self else { return }
            guard let city = places?.first?.locality else { return }
            Task { @MainActor in
                self.userCity = city
                print("📍User's city: \(city)")
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error){
        print("Location error:", error.localizedDescription)
    }
    func requestOneTimeLocation() {
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        manager.requestLocation()
    }
}
