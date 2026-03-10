
import SwiftUI

struct CityWeatherView: View {
    let vm: HomePresenter.CityWeatherViewModel

    var body: some View {
        VStack(spacing: 16) {
            Text(vm.city)
                .poppinFont(.bold, 32)
                .foregroundColor(.white)

            Text(vm.date)
                .interFont(.regular, 14)
                .foregroundColor(.white.opacity(0.85))

            Image(systemName: vm.iconName)
                .font(.system(size: 60, weight: .regular))
                .foregroundColor(.white)

            Text(vm.temperature)
                .font(.system(size: 72, weight: .light))
                .foregroundColor(.white)

            Text(vm.condition)
                .interFont(.medium, 16)
                .foregroundColor(.white.opacity(0.9))

            Text("H:\(vm.high)  L:\(vm.low)")
                .interFont(.medium, 14)
                .foregroundColor(.white.opacity(0.9))

            Spacer()
        }
        .padding(.top, 40)
        .padding(.horizontal, 20)
    }
}
