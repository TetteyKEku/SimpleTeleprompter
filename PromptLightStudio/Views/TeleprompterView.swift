import SwiftUI

struct TeleprompterView: View {
    let script: String
    @ObservedObject var preferences: AppPreferences
    @EnvironmentObject private var controller: TeleprompterController

    private let ticker = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { proxy in
            let sidePadding = max(28, min(72, proxy.size.width * 0.08))
            let readableWidth = max(220, proxy.size.width - (sidePadding * 2))
            let startY = max(52, proxy.size.height * 0.56)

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

                Text(displayText)
                    .font(.system(size: preferences.promptFontSize, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(preferences.alignment.textAlignment)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(preferences.promptFontSize * 0.22)
                    .frame(width: readableWidth, alignment: preferences.alignment.frameAlignment)
                    .shadow(color: .black.opacity(0.85), radius: 10, x: 0, y: 3)
                    .offset(y: startY + controller.scrollOffset)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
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
