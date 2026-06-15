import AVFoundation
import SwiftUI

enum AppearanceMode: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

enum ScriptAlignment: String, CaseIterable, Identifiable {
    case left
    case center

    var id: String { rawValue }

    var label: String {
        switch self {
        case .left: return "Left"
        case .center: return "Center"
        }
    }

    var textAlignment: TextAlignment {
        switch self {
        case .left: return .leading
        case .center: return .center
        }
    }

    var frameAlignment: Alignment {
        switch self {
        case .left: return .leading
        case .center: return .center
        }
    }
}

enum RecordingFormat: String, CaseIterable, Identifiable {
    case horizontal
    case vertical

    var id: String { rawValue }

    var label: String {
        switch self {
        case .horizontal: return "Horizontal"
        case .vertical: return "Vertical"
        }
    }

    var shortLabel: String {
        switch self {
        case .horizontal: return "16:9"
        case .vertical: return "9:16"
        }
    }

    var fileNameComponent: String {
        switch self {
        case .horizontal: return "Horizontal"
        case .vertical: return "Vertical"
        }
    }

    var symbolName: String {
        switch self {
        case .horizontal: return "rectangle"
        case .vertical: return "rectangle.portrait"
        }
    }

    var aspectRatio: CGFloat {
        switch self {
        case .horizontal: return 16.0 / 9.0
        case .vertical: return 9.0 / 16.0
        }
    }

    var captureOrientation: AVCaptureVideoOrientation {
        switch self {
        case .horizontal: return .landscapeRight
        case .vertical: return .portrait
        }
    }
}

final class AppPreferences: ObservableObject {
    private enum Keys {
        static let scriptFontSize = "scriptFontSize"
        static let promptFontSize = "promptFontSize"
        static let scrollSpeed = "scrollSpeed"
        static let mirrorMode = "mirrorMode"
        static let lightEnabled = "lightEnabled"
        static let lightIntensity = "lightIntensity"
        static let appearanceMode = "appearanceMode"
        static let alignment = "alignment"
        static let recordingFormat = "recordingFormat"
        static let eyeContactGuideEnabled = "eyeContactGuideEnabled"
        static let eyeLinePosition = "eyeLinePosition"
    }

    @Published var scriptFontSize: Double {
        didSet { defaults.set(scriptFontSize, forKey: Keys.scriptFontSize) }
    }

    @Published var promptFontSize: Double {
        didSet { defaults.set(promptFontSize, forKey: Keys.promptFontSize) }
    }

    @Published var scrollSpeed: Double {
        didSet { defaults.set(scrollSpeed, forKey: Keys.scrollSpeed) }
    }

    @Published var mirrorMode: Bool {
        didSet { defaults.set(mirrorMode, forKey: Keys.mirrorMode) }
    }

    @Published var lightEnabled: Bool {
        didSet { defaults.set(lightEnabled, forKey: Keys.lightEnabled) }
    }

    @Published var lightIntensity: Double {
        didSet { defaults.set(lightIntensity, forKey: Keys.lightIntensity) }
    }

    @Published var appearanceMode: AppearanceMode {
        didSet { defaults.set(appearanceMode.rawValue, forKey: Keys.appearanceMode) }
    }

    @Published var alignment: ScriptAlignment {
        didSet { defaults.set(alignment.rawValue, forKey: Keys.alignment) }
    }

    @Published var recordingFormat: RecordingFormat {
        didSet { defaults.set(recordingFormat.rawValue, forKey: Keys.recordingFormat) }
    }

    @Published var eyeContactGuideEnabled: Bool {
        didSet { defaults.set(eyeContactGuideEnabled, forKey: Keys.eyeContactGuideEnabled) }
    }

    @Published var eyeLinePosition: Double {
        didSet { defaults.set(eyeLinePosition, forKey: Keys.eyeLinePosition) }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        scriptFontSize = defaults.object(forKey: Keys.scriptFontSize) as? Double ?? 18
        promptFontSize = defaults.object(forKey: Keys.promptFontSize) as? Double ?? 44
        scrollSpeed = defaults.object(forKey: Keys.scrollSpeed) as? Double ?? 42
        mirrorMode = defaults.object(forKey: Keys.mirrorMode) as? Bool ?? false
        lightEnabled = defaults.object(forKey: Keys.lightEnabled) as? Bool ?? false
        lightIntensity = defaults.object(forKey: Keys.lightIntensity) as? Double ?? 0.45
        eyeContactGuideEnabled = defaults.object(forKey: Keys.eyeContactGuideEnabled) as? Bool ?? true
        eyeLinePosition = defaults.object(forKey: Keys.eyeLinePosition) as? Double ?? 0.30

        let appearanceValue = defaults.string(forKey: Keys.appearanceMode) ?? AppearanceMode.system.rawValue
        appearanceMode = AppearanceMode(rawValue: appearanceValue) ?? .system

        let alignmentValue = defaults.string(forKey: Keys.alignment) ?? ScriptAlignment.center.rawValue
        alignment = ScriptAlignment(rawValue: alignmentValue) ?? .center

        let recordingFormatValue = defaults.string(forKey: Keys.recordingFormat) ?? RecordingFormat.horizontal.rawValue
        recordingFormat = RecordingFormat(rawValue: recordingFormatValue) ?? .horizontal
    }
}
