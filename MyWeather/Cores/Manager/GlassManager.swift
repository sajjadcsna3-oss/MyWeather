
import SwiftUI
import Combine
@MainActor
final class GlassManager: ObservableObject {
    @AppStorage("GlassStyle") private var storedStyle: String = GlassStyle.standard.rawValue

    var style: GlassStyle {
        get { GlassStyle(rawValue: storedStyle) ?? .standard }
        set { storedStyle = newValue.rawValue }
    }
}
