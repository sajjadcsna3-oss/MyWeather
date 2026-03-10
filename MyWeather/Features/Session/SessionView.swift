
import SwiftUI

struct SessionView: View {

    @EnvironmentObject private var sessionManager: AppSessionManager
    @State private var path = NavigationPath()

    var body: some View {

        Group {

            switch sessionManager.sessionState {

            case .permissionRequired:
                SplashFlow()

            case .home:

                if #available(iOS 17.0, *) {
                    TabbarFlow()
                } else {
                    TabbarView(router: AppRouter(path: $path))
                }
            }
        }
    }
}
