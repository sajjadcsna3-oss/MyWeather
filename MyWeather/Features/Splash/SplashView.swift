
import SwiftUI

struct SplashView: View {
    let router: AppRouter

    var body: some View {
        ZStack {
          
                Image("background")
                    .resizable()
                   
                    .clipped()
            
           

            VStack(spacing: 16) {
                Spacer()

                Text("Weather")
                    .poppinFont(.bold, 34)
                    .foregroundColor(.white)

                Text("Weather, beautifully.")
                    .interFont(.regular, 16)
                    .foregroundColor(.white.opacity(0.85))

                Spacer()

                Button {
                    router.push(.locationPermission)
                } label: {
                    Text("Continue")
                        .poppinFont(.semibold, 17)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 55)
                        .liquidGlassEffect(in: Capsule())
                }
                .padding(.horizontal, 30)

                Spacer().frame(height: 30)
            }
        }
        .navigationBarBackButtonHidden()
    }
}
