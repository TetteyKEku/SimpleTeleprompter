import AppKit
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
            let startY = max(52, proxy.size.height * preferences.eyeLinePosition)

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

                if preferences.eyeContactGuideEnabled {
                    EyeContactGuideView()
                        .position(x: proxy.size.width / 2, y: startY)
                        .allowsHitTesting(false)
                }
            }
            .overlay {
                ManualPrompterInputView { delta in
                    controller.adjust(by: delta)
                }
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

private struct EyeContactGuideView: View {
    var body: some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(Color.white.opacity(0.32))
                .frame(width: 92, height: 1)

            Image(systemName: "camera.viewfinder")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white.opacity(0.82))
                .padding(8)
                .background(.black.opacity(0.32), in: Circle())

            Rectangle()
                .fill(Color.white.opacity(0.32))
                .frame(width: 92, height: 1)
        }
        .shadow(color: .black.opacity(0.65), radius: 8, x: 0, y: 2)
    }
}

private struct ManualPrompterInputView: NSViewRepresentable {
    let onAdjust: (CGFloat) -> Void

    func makeNSView(context: Context) -> ManualPrompterInputNSView {
        ManualPrompterInputNSView(onAdjust: onAdjust)
    }

    func updateNSView(_ nsView: ManualPrompterInputNSView, context: Context) {
        nsView.onAdjust = onAdjust
    }
}

private final class ManualPrompterInputNSView: NSView {
    var onAdjust: (CGFloat) -> Void

    private var lastDragY: CGFloat?

    init(onAdjust: @escaping (CGFloat) -> Void) {
        self.onAdjust = onAdjust
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) {
        nil
    }

    override var acceptsFirstResponder: Bool {
        true
    }

    override func scrollWheel(with event: NSEvent) {
        let multiplier: CGFloat = event.hasPreciseScrollingDeltas ? 1.4 : 8
        onAdjust(event.scrollingDeltaY * multiplier)
    }

    override func mouseDown(with event: NSEvent) {
        lastDragY = event.locationInWindow.y
    }

    override func mouseDragged(with event: NSEvent) {
        let currentY = event.locationInWindow.y
        if let lastDragY {
            onAdjust(currentY - lastDragY)
        }
        lastDragY = currentY
    }

    override func mouseUp(with event: NSEvent) {
        lastDragY = nil
    }
}
