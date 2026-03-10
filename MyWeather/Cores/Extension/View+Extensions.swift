import SwiftUI

extension View {
    
    func poppinFont(_ fontWeight: PoppinFontWeight? = .regular, _ size: CGFloat? = nil) -> some View {
        self.font(.poppinFont(fontWeight ?? .regular, size ?? 16))
    }
    
    func interFont(_ fontWeight: InterFontWeight? = .regular, _ size: CGFloat? = nil) -> some View {
        self.font(.interFont(fontWeight ?? .regular, size ?? 16))
    }
    
    func hideKeyboard() -> some View {
        self.modifier(HideKeyboardModifier())
    }
    
    @ViewBuilder
    func liquidGlassEffect<S: Shape>(
        in shape: S,
        tint: Color? = .white,
        interactive: Bool = false
    ) -> some View {
        modifier(
            LiquidGlassModifier(
                shape: shape,
                tint: tint,
                interactive: interactive
            )
        )
    }
    
    @ViewBuilder
    func glassContainer(
        spacing: CGFloat = 12,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        
        if #available(iOS 17, *) {
            GlassEffectContainer(spacing: spacing) {
                content()
            }
        } else {
            content()
        }
    }
}
