import SwiftUI
import CoreLocation

struct LocationPermissionView: View {

    @ObservedObject private var locationManager = LocationManager.shared

    @EnvironmentObject var sessionManager: AppSessionManager

    @State private var didTriggerFallback = false

    var body: some View {
        ZStack {
        
                Image("background")
                    .resizable()
                    .clipped()
            
            

            content
        }
        .navigationBarBackButtonHidden()
        .onAppear {
            if locationManager.authorizationStatus == .authorizedAlways ||
                locationManager.authorizationStatus == .authorizedWhenInUse {
                LocationManager.shared.requestOneTimeLocation()
                startFallbackTimerIfNeeded()
            }
        }
        .onChange(of: locationManager.authorizationStatus) { _, status in
            if status == .authorizedAlways || status == .authorizedWhenInUse {
                LocationManager.shared.requestOneTimeLocation()
                startFallbackTimerIfNeeded()
            }
        }
        .onReceive(locationManager.$userCity) { city in
            if let city, !city.isEmpty {
                sessionManager.setHomeIfCityAvailable(city: city)
            }
        }
    }

    @ViewBuilder
    private var content: some View {

        let authorized = (locationManager.authorizationStatus == .authorizedAlways ||
                          locationManager.authorizationStatus == .authorizedWhenInUse)

        if authorized {
            ProgressView("Loading...")
                .foregroundColor(.white)
        } else {
            VStack(spacing: 25) {
                Spacer()

                Image(systemName: "location")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60, height: 60)
                    .padding(20)
                    .liquidGlassEffect(in: Circle(), tint: .blue.opacity(0.7))

                VStack(spacing: 10) {
                    Text("Enable Location Access")
                        .poppinFont(.bold, 26)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    Text("Allow to access your location to show accurate local weather and forecasts.")
                        .interFont(.regular, 15)
                        .foregroundColor(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                }

                Spacer()

                VStack(spacing: 15) {
                    Button {
                        LocationManager.shared.requestLocationAccess()
                    } label: {
                        Text("Allow Location")
                            .poppinFont(.semibold, 17)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .liquidGlassEffect(in: Capsule())
                    }
                    .padding(.horizontal, 30)

                    if locationManager.authorizationStatus == .denied ||
                        locationManager.authorizationStatus == .restricted {

                        Button {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            Text("Open Settings")
                                .poppinFont(.medium, 16)
                                .foregroundColor(.white.opacity(0.9))
                        }
                    }
                }

                Spacer()
            }
        }
    }

    private func startFallbackTimerIfNeeded() {
        guard !didTriggerFallback else { return }
        didTriggerFallback = true

        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            if sessionManager.sessionState != .home {
                sessionManager.sessionState = .home
            }
        }
    }
}
