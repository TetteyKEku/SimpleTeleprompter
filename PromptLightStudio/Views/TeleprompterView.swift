import SwiftUI

struct TeleprompterView: View {
    let script: String
    @ObservedObject var preferences: AppPreferences
    @EnvironmentObject private var controller: TeleprompterController

    private let ticker = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.45),
                        Color.black.opacity(0.06),
                        Color.black.opacity(0.45)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(spacing: 32) {
                    Spacer(minLength: proxy.size.height)

                    Text(displayText)
                        .font(.system(size: preferences.promptFontSize, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(preferences.alignment.textAlignment)
                        .lineSpacing(preferences.promptFontSize * 0.22)
                        .frame(maxWidth: .infinity, alignment: preferences.alignment.frameAlignment)
                        .padding(.horizontal, 56)
                        .shadow(color: .black.opacity(0.85), radius: 10, x: 0, y: 3)

                    Spacer(minLength: proxy.size.height)
                }
                .offset(y: controller.scrollOffset)
                .scaleEffect(x: preferences.mirrorMode ? -1 : 1, y: 1)
            }
            .clipped()
            .onReceive(ticker) { _ in
                controller.tick(speed: preferences.scrollSpeed)
            }
            .onChange(of: script) { _ in
                controller.reset()
            }
        }
        .accessibilityLabel("Teleprompter overlay")
    }

    private var displayText: String {
        let trimmed = script.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Your script will appear here." : script
    }
}
