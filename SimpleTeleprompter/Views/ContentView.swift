import AppKit
import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var cameraManager: CameraManager
    @EnvironmentObject private var preferences: AppPreferences
    @EnvironmentObject private var prompter: TeleprompterController

    @State private var script = UserDefaults.standard.string(forKey: "currentScript") ?? ""
    @State private var showPromptPreview = true
    @State private var countdown: Int?
    @State private var showEmptyScriptAlert = false

    var body: some View {
        GeometryReader { proxy in
            let layout = WindowLayout(windowSize: proxy.size)

            VStack(spacing: 0) {
                topBar(layout: layout)
                Divider()

                mainContent(layout: layout)

                Divider()
                bottomBar(layout: layout)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 920, minHeight: 680)
        .background(Color(nsColor: .windowBackgroundColor))
        .onAppear {
            cameraManager.prepareSession()
        }
        .onChange(of: script) { newValue in
            UserDefaults.standard.set(newValue, forKey: "currentScript")
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.willTerminateNotification)) { _ in
            if cameraManager.isRecording {
                cameraManager.stopRecording()
            }
        }
        .alert("Script is empty", isPresented: $showEmptyScriptAlert) {
            Button("Load Sample") {
                script = SampleScript.text
            }
            Button("Record Anyway") {
                startRecording(ignoreEmptyScript: true)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Add a script before starting the teleprompter, or record a clean camera take without scrolling text.")
        }
    }

    @ViewBuilder
    private func topBar(layout: WindowLayout) -> some View {
        Group {
            if layout.isCompactTopBar {
                VStack(alignment: .leading, spacing: 14) {
                    topBarTitle
                    topBarControls(layout: layout)
                }
            } else {
                HStack(alignment: .top, spacing: 20) {
                    topBarTitle
                    Spacer(minLength: 16)
                    topBarControls(layout: layout)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    private var topBarTitle: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Simple Teleprompter")
                .font(.title2.weight(.semibold))
            Text(cameraManager.statusMessage)
                .font(.callout)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .fixedSize(horizontal: true, vertical: false)
        .layoutPriority(1)
    }

    @ViewBuilder
    private func topBarControls(layout: WindowLayout) -> some View {
        if layout.isNarrowTopControls {
            VStack(alignment: .leading, spacing: 12) {
                formatPicker(width: layout.compactFormatPickerWidth)
                themePicker(width: layout.compactThemePickerWidth)
                revealLastVideoButton
            }
        } else if layout.isCompactTopBar {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .bottom, spacing: 16) {
                    formatPicker(width: layout.formatPickerWidth)
                    themePicker(width: layout.themePickerWidth)
                }
                revealLastVideoButton
            }
        } else {
            HStack(alignment: .bottom, spacing: 16) {
                formatPicker(width: layout.formatPickerWidth)
                themePicker(width: layout.themePickerWidth)
                revealLastVideoButton
            }
        }
    }

    private func formatPicker(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Format")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)

            Picker("", selection: $preferences.recordingFormat) {
                ForEach(RecordingFormat.allCases) { format in
                    Label(format.label, systemImage: format.symbolName).tag(format)
                }
            }
            .labelsHidden()
            .pickerStyle(.segmented)
            .frame(width: width)
        }
        .disabled(cameraManager.isRecording)
        .help("Choose horizontal 16:9 or vertical 9:16 recording.")
    }

    private func themePicker(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Theme")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)

            Picker("", selection: $preferences.appearanceMode) {
                ForEach(AppearanceMode.allCases) { mode in
                    Text(mode.label).tag(mode)
                }
            }
            .labelsHidden()
            .pickerStyle(.segmented)
            .frame(width: width)
        }
    }

    private var revealLastVideoButton: some View {
        Button("Reveal Last Video") {
            if let url = cameraManager.lastSavedURL {
                NSWorkspace.shared.activateFileViewerSelecting([url])
            }
        }
        .fixedSize(horizontal: true, vertical: false)
        .disabled(cameraManager.lastSavedURL == nil)
    }

    @ViewBuilder
    private func mainContent(layout: WindowLayout) -> some View {
        if layout.isStackedMain {
            VStack(spacing: 0) {
                editorPanel
                    .frame(maxWidth: .infinity)
                    .frame(height: layout.stackedEditorHeight, alignment: .top)

                Divider()

                cameraStage
            }
        } else {
            HStack(spacing: 0) {
                editorPanel
                    .frame(width: layout.sidebarWidth)
                    .frame(maxHeight: .infinity, alignment: .top)

                Divider()

                cameraStage
            }
        }
    }

    private var editorPanel: some View {
        ScriptEditorView(script: $script, preferences: preferences)
            .frame(maxHeight: .infinity, alignment: .top)
    }

    private var cameraStage: some View {
        CameraStageView(
            script: script,
            showPromptPreview: showPromptPreview,
            countdown: countdown
        )
    }

    @ViewBuilder
    private func bottomBar(layout: WindowLayout) -> some View {
        if layout.isCompactBottomBar {
            compactBottomBar(layout: layout)
        } else {
            regularBottomBar
        }
    }

    private var regularBottomBar: some View {
        HStack(spacing: 18) {
            Button(action: recordButtonTapped) {
                Label(
                    cameraManager.isRecording ? "Stop Recording" : "Record",
                    systemImage: cameraManager.isRecording ? "stop.circle.fill" : "record.circle"
                )
            }
            .buttonStyle(.borderedProminent)
            .tint(cameraManager.isRecording ? .red : .accentColor)

            Button(action: { prompter.toggle() }) {
                Label(
                    prompter.isScrolling ? "Pause Scroll" : "Start Scroll",
                    systemImage: prompter.isScrolling ? "pause.fill" : "play.fill"
                )
            }

            Button {
                prompter.reset()
            } label: {
                Label("Reset", systemImage: "arrow.counterclockwise")
            }

            Text(formatDuration(cameraManager.recordingDuration))
                .font(.system(.title3, design: .monospaced).weight(.semibold))
                .foregroundStyle(cameraManager.isRecording ? .red : .secondary)
                .frame(width: 96, alignment: .leading)

            Divider()
                .frame(height: 28)

            VStack(alignment: .leading, spacing: 4) {
                Text("Speed \(Int(preferences.scrollSpeed))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Slider(value: $preferences.scrollSpeed, in: 12...120)
                    .frame(width: 160)
            }

            Toggle("Prompter", isOn: $showPromptPreview)
                .toggleStyle(.switch)

            Toggle("Light", isOn: $preferences.lightEnabled)
                .toggleStyle(.switch)

            if preferences.lightEnabled {
                Slider(value: $preferences.lightIntensity, in: 0.1...1.0)
                    .frame(width: 120)
            }

            Spacer()

            Button("Stop") {
                stopRecording()
            }
            .keyboardShortcut(.cancelAction)
            .disabled(!cameraManager.isRecording && !prompter.isScrolling)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    private func compactBottomBar(layout: WindowLayout) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                compactActionButtons
                Spacer(minLength: 16)
                compactDurationAndStop
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 18) {
                    speedControl
                    bottomToggles
                    if preferences.lightEnabled {
                        lightIntensityControl
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    speedControl
                    bottomToggles
                    if preferences.lightEnabled {
                        lightIntensityControl
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    private var compactActionButtons: some View {
        HStack(spacing: 12) {
            Button(action: recordButtonTapped) {
                Label(
                    cameraManager.isRecording ? "Stop Recording" : "Record",
                    systemImage: cameraManager.isRecording ? "stop.circle.fill" : "record.circle"
                )
            }
            .buttonStyle(.borderedProminent)
            .tint(cameraManager.isRecording ? .red : .accentColor)

            Button(action: { prompter.toggle() }) {
                Label(
                    prompter.isScrolling ? "Pause Scroll" : "Start Scroll",
                    systemImage: prompter.isScrolling ? "pause.fill" : "play.fill"
                )
            }

            Button {
                prompter.reset()
            } label: {
                Label("Reset", systemImage: "arrow.counterclockwise")
            }
        }
    }

    private var compactDurationAndStop: some View {
        HStack(spacing: 16) {
            Text(formatDuration(cameraManager.recordingDuration))
                .font(.system(.title3, design: .monospaced).weight(.semibold))
                .foregroundStyle(cameraManager.isRecording ? .red : .secondary)
                .frame(minWidth: 84, alignment: .trailing)

            Button("Stop") {
                stopRecording()
            }
            .keyboardShortcut(.cancelAction)
            .disabled(!cameraManager.isRecording && !prompter.isScrolling)
        }
    }

    private var speedControl: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Speed \(Int(preferences.scrollSpeed))")
                .font(.caption)
                .foregroundStyle(.secondary)
            Slider(value: $preferences.scrollSpeed, in: 12...120)
                .frame(minWidth: 150, idealWidth: 160, maxWidth: 220)
        }
    }

    private var bottomToggles: some View {
        HStack(spacing: 16) {
            Toggle("Prompter", isOn: $showPromptPreview)
                .toggleStyle(.switch)

            Toggle("Light", isOn: $preferences.lightEnabled)
                .toggleStyle(.switch)
        }
    }

    private var lightIntensityControl: some View {
        Slider(value: $preferences.lightIntensity, in: 0.1...1.0)
            .frame(minWidth: 120, idealWidth: 140, maxWidth: 180)
    }

    private func recordButtonTapped() {
        cameraManager.isRecording ? stopRecording() : startRecording()
    }

    private func startRecording(ignoreEmptyScript: Bool = false) {
        let isScriptEmpty = script.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        guard ignoreEmptyScript || !isScriptEmpty else {
            showEmptyScriptAlert = true
            return
        }

        guard countdown == nil else { return }

        Task { @MainActor in
            for number in [3, 2, 1] {
                countdown = number
                try? await Task.sleep(nanoseconds: 750_000_000)
            }
            countdown = nil
            showPromptPreview = true
            prompter.reset()
            prompter.start()
            cameraManager.startRecording(format: preferences.recordingFormat)
        }
    }

    private func stopRecording() {
        prompter.pause()
        cameraManager.stopRecording()
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let totalSeconds = Int(duration)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

private struct WindowLayout {
    let windowSize: CGSize

    var isCompactTopBar: Bool {
        windowSize.width < 1360
    }

    var isNarrowTopControls: Bool {
        windowSize.width < 1080
    }

    var isStackedMain: Bool {
        windowSize.width < 1220 || windowSize.height < 760
    }

    var isCompactBottomBar: Bool {
        windowSize.width < 1360 || windowSize.height < 820
    }

    var sidebarWidth: CGFloat {
        min(max(windowSize.width * 0.30, 320), 400)
    }

    var stackedEditorHeight: CGFloat {
        min(max(windowSize.height * 0.40, 330), 460)
    }

    var formatPickerWidth: CGFloat {
        isCompactTopBar ? 210 : 230
    }

    var themePickerWidth: CGFloat {
        isCompactTopBar ? 190 : 210
    }

    var compactFormatPickerWidth: CGFloat {
        min(max(windowSize.width - 72, 220), 280)
    }

    var compactThemePickerWidth: CGFloat {
        min(max(windowSize.width - 72, 220), 280)
    }
}

private struct CameraStageView: View {
    let script: String
    let showPromptPreview: Bool
    let countdown: Int?

    @EnvironmentObject private var cameraManager: CameraManager
    @EnvironmentObject private var preferences: AppPreferences

    var body: some View {
        ZStack {
            Color(nsColor: .underPageBackgroundColor)

            ZStack {
                Color.black

                CameraPreviewView(session: cameraManager.session)

                if preferences.lightEnabled {
                    LightPanelView(intensity: preferences.lightIntensity)
                }

                if showPromptPreview {
                    TeleprompterView(script: script, preferences: preferences)
                }

                if let countdown {
                    Text("\(countdown)")
                        .font(.system(size: 112, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.8), radius: 16, x: 0, y: 4)
                        .transition(.scale.combined(with: .opacity))
                }

                if !cameraManager.isReady {
                    VStack(spacing: 16) {
                        Image(systemName: "video.slash")
                            .font(.system(size: 42, weight: .semibold))
                        Text(cameraManager.statusMessage)
                            .font(.headline)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 420)
                        Button("Retry Camera Setup") {
                            cameraManager.prepareSession()
                        }
                    }
                    .foregroundStyle(.white)
                    .padding(28)
                    .background(.black.opacity(0.62), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
            .aspectRatio(preferences.recordingFormat.aspectRatio, contentMode: .fit)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .topTrailing) {
                Label(preferences.recordingFormat.shortLabel, systemImage: preferences.recordingFormat.symbolName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.black.opacity(0.50), in: Capsule())
                    .padding(12)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.secondary.opacity(0.20))
        }
        .padding(20)
    }
}
