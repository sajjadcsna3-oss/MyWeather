
import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var presenter: HomePresenter

    @State private var cityInput: String = ""
    @FocusState private var isSearchFocused: Bool

    private var canSearch: Bool {
        !cityInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var currentVM: HomePresenter.CityWeatherViewModel? {
        guard !presenter.cityWeathers.isEmpty else { return nil }
        if presenter.cityWeathers.indices.contains(presenter.selectedCityIndex) {
            return presenter.cityWeathers[presenter.selectedCityIndex]
        }
        return presenter.cityWeathers.first
    }

    var body: some View {
        ZStack {
            
                Image("background")
                    .resizable()
                    
                    .clipped()
            

            VStack(spacing: 14) {
                header

                searchBar

                currentWeatherCard

                forecastList
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
        .task {
        
        }
    }


    private var header: some View {
        HStack {
            Text("Weather")
                .poppinFont(.bold, 28)
                .foregroundColor(.white)
            Spacer()
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.white.opacity(0.8))

            TextField("Search for a city", text: $cityInput)
                .foregroundColor(.white)
                .focused($isSearchFocused)
                .submitLabel(.search)
                .onSubmit { Task { await performSearch() } }

            Button("Search") {
                Task { await performSearch() }
            }
            .disabled(!canSearch)
            .foregroundColor(.white)
            .opacity(canSearch ? 1 : 0.5)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .liquidGlassEffect(in: RoundedRectangle(cornerRadius: 16))
    }

    private func performSearch() async {
        let q = cityInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        await presenter.addCity(q)
        // move to last added city (your presenter appends cities)
        presenter.selectedCityIndex = max(0, presenter.cityWeathers.count - 1)
        cityInput = ""
        isSearchFocused = false
    }

    private var currentWeatherCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let vm = currentVM {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(vm.city)
                            .poppinFont(.semibold, 20)
                            .foregroundColor(.white)

                        Text(vm.condition)
                            .interFont(.regular, 14)
                            .foregroundColor(.white.opacity(0.85))
                    }

                    Spacer()

                    Image(systemName: vm.iconName)
                        .font(.system(size: 34))
                        .foregroundColor(.white)
                }

                Text(vm.temperature)
                    .font(.system(size: 64, weight: .light))
                    .foregroundColor(.white)

                HStack {
                    Label("\(vm.humidity)%", systemImage: "humidity.fill")
                        .foregroundColor(.white.opacity(0.9))
                        .font(.system(size: 13, weight: .medium))

                    Spacer()

                    Label(String(format: "%.1f", vm.windSpeed), systemImage: "wind")
                        .foregroundColor(.white.opacity(0.9))
                        .font(.system(size: 13, weight: .medium))
                }
            } else {
                Text("Search for a city to see weather")
                    .interFont(.regular, 14)
                    .foregroundColor(.white.opacity(0.85))
            }

            if let error = presenter.errorMessage, !error.isEmpty {
                Text(error)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.top, 6)
            }

            if presenter.isLoading {
                ProgressView()
                    .tint(.white)
                    .padding(.top, 6)
            }
        }
        .padding(16)
        .liquidGlassEffect(in: RoundedRectangle(cornerRadius: 20))
    }


    private var forecastList: some View {
        List {
            Section {
                if let vm = currentVM {
            
                    ForEach(vm.daily) { day in
                        HStack {
                            Text(day.dayLabel)
                                .foregroundColor(.white)

                            Spacer()

                            Image(systemName: day.iconName)
                                .foregroundColor(.white.opacity(0.95))

                            Text("\(day.min) / \(day.max)")
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .padding(.vertical, 6)
                        .listRowBackground(Color.clear)
                    }
                } else {
                    Text("No forecast yet")
                        .foregroundColor(.white.opacity(0.8))
                        .listRowBackground(Color.clear)
                }
            } header: {
                Text("7-Day Forecast")
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .refreshable {
            await presenter.refreshSelectedCity()
        }
        .liquidGlassEffect(
            in: RoundedRectangle(cornerRadius: 20),
            tint: .white.opacity(0.08)
        )
    }
}
