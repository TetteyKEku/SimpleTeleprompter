import SwiftUI

final class TeleprompterController: ObservableObject {
    @Published var isScrolling = false
    @Published var scrollOffset: CGFloat = 0

    private var lastTick = Date()

    func start() {
        isScrolling = true
        lastTick = Date()
    }

    func pause() {
        isScrolling = false
        lastTick = Date()
    }

    func toggle() {
        isScrolling ? pause() : start()
    }

    func reset() {
        scrollOffset = 0
        lastTick = Date()
    }

    func adjust(by delta: CGFloat) {
        scrollOffset += delta
        lastTick = Date()
    }

    func tick(speed: Double) {
        let now = Date()
        defer { lastTick = now }

        guard isScrolling else { return }
        let delta = now.timeIntervalSince(lastTick)
        scrollOffset -= CGFloat(delta * speed)
    }
}
