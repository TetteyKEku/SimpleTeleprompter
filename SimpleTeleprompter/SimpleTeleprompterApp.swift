import SwiftUI

@main
struct SimpleTeleprompterApp: App {
    @StateObject private var cameraManager = CameraManager()
    @StateObject private var preferences = AppPreferences()
    @StateObject private var prompter = TeleprompterController()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(cameraManager)
                .environmentObject(preferences)
                .environmentObject(prompter)
                .preferredColorScheme(preferences.appearanceMode.colorScheme)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)
    }
}
