import SwiftUI

struct LightPanelView: View {
    let intensity: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.white.opacity(intensity * 0.22)

                HStack(spacing: 0) {
                    Spacer()
                    Rectangle()
                        .fill(Color.white.opacity(intensity * 0.85))
                        .frame(width: max(180, proxy.size.width * 0.28))
                }

                LinearGradient(
                    colors: [
                        Color.white.opacity(intensity * 0.35),
                        Color.white.opacity(intensity * 0.10),
                        Color.clear
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .blendMode(.screen)
            .allowsHitTesting(false)
        }
    }
}
