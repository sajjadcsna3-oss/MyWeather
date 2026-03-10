
import SwiftUI

struct AppRouter {
    @Binding var path: NavigationPath

    init(path: Binding<NavigationPath>) {
        self._path = path
    }

    func push(_ route: AppRoute) {
        path.append(route)
    }

    func push(_ route: SplashRoute) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path.removeLast(path.count)
    }
}
