
import SwiftUI

struct TabbarView: View {
    let router: AppRouter
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(0)

            AddCitiesView(router: router)
                .tabItem { Label("Cities", systemImage: "list.bullet") }
                .tag(1)
        }
    }
}
