import AppKit
import AVFoundation
import SwiftUI
import UniformTypeIdentifiers

final class CameraManager: NSObject, ObservableObject {
    @Published private(set) var session = AVCaptureSession()
    @Published private(set) var isReady = false
    @Published private(set) var isSessionRunning = false
    @Published private(set) var isRecording = false
    @Published private(set) var recordingDuration: TimeInterval = 0
    @Published var statusMessage = "Checking camera permissions..."
    @Published var lastSavedURL: URL?

    private let sessionQueue = DispatchQueue(label: "app.simpleteleprompter.capture.session")
    private let movieOutput = AVCaptureMovieFileOutput()
    private var durationTimer: Timer?
    private var recordingStartDate: Date?
    private var didConfigureSession = false

    func prepareSession() {
        statusMessage = "Checking camera and microphone permissions..."

        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            break
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] _ in
                DispatchQueue.main.async { self?.prepareSession() }
            }
            return
        case .denied, .restricted:
            isReady = false
            statusMessage = "Camera permission is denied. Enable it in System Settings > Privacy & Security > Camera."
            return
        @unknown default:
            isReady = false
            statusMessage = "Camera permission is in an unknown state."
            return
        }

        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized:
            break
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .audio) { [weak self] _ in
                DispatchQueue.main.async { self?.prepareSession() }
            }
            return
        case .denied, .restricted:
            isReady = false
            statusMessage = "Microphone permission is denied. Enable it in System Settings > Privacy & Security > Microphone."
            return
        @unknown default:
            isReady = false
            statusMessage = "Microphone permission is in an unknown state."
            return
        }

        configureSessionIfNeeded()
    }

    func startRecording(format: RecordingFormat) {
        guard isReady else {
            statusMessage = "Camera is not ready yet."
            prepareSession()
            return
        }

        guard !movieOutput.isRecording else { return }

        let fileName = "SimpleTeleprompter_\(format.fileNameComponent)_Recording_\(Self.timestamp()).mov"
        let outputURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        try? FileManager.default.removeItem(at: outputURL)

        sessionQueue.async { [weak self] in
            guard let self else { return }
            if !self.session.isRunning {
                self.session.startRunning()
            }
            self.applyRecordingFormat(format)
            self.movieOutput.startRecording(to: outputURL, recordingDelegate: self)
        }
    }

    func stopRecording() {
        guard movieOutput.isRecording else {
            finishDurationTimer()
            isRecording = false
            return
        }

        statusMessage = "Finishing recording..."
        sessionQueue.async { [weak self] in
            self?.movieOutput.stopRecording()
        }
    }

    func stopSession() {
        sessionQueue.async { [weak self] in
            guard let self, self.session.isRunning else { return }
            self.session.stopRunning()
            DispatchQueue.main.async {
                self.isSessionRunning = false
            }
        }
    }

    private func configureSessionIfNeeded() {
        guard !didConfigureSession else {
            startSessionIfNeeded()
            return
        }

        sessionQueue.async { [weak self] in
            guard let self else { return }

            do {
                let discovery = AVCaptureDevice.DiscoverySession(
                    deviceTypes: [.builtInWideAngleCamera, .externalUnknown],
                    mediaType: .video,
                    position: .unspecified
                )

                guard let videoDevice = discovery.devices.first ?? AVCaptureDevice.default(for: .video) else {
                    DispatchQueue.main.async {
                        self.isReady = false
                        self.statusMessage = "No camera was detected."
                    }
                    return
                }

                guard let audioDevice = AVCaptureDevice.default(for: .audio) else {
                    DispatchQueue.main.async {
                        self.isReady = false
                        self.statusMessage = "No microphone was detected."
                    }
                    return
                }

                let videoInput = try AVCaptureDeviceInput(device: videoDevice)
                let audioInput = try AVCaptureDeviceInput(device: audioDevice)

                self.session.beginConfiguration()
                self.session.sessionPreset = .high

                self.session.inputs.forEach { self.session.removeInput($0) }
                self.session.outputs.forEach { self.session.removeOutput($0) }

                guard self.session.canAddInput(videoInput) else {
                    self.session.commitConfiguration()
                    DispatchQueue.main.async {
                        self.isReady = false
                        self.statusMessage = "The selected camera cannot be used."
                    }
                    return
                }
                self.session.addInput(videoInput)

                guard self.session.canAddInput(audioInput) else {
                    self.session.commitConfiguration()
                    DispatchQueue.main.async {
                        self.isReady = false
                        self.statusMessage = "The selected microphone cannot be used."
                    }
                    return
                }
                self.session.addInput(audioInput)

                guard self.session.canAddOutput(self.movieOutput) else {
                    self.session.commitConfiguration()
                    DispatchQueue.main.async {
                        self.isReady = false
                        self.statusMessage = "Movie recording output could not be configured."
                    }
                    return
                }
                self.session.addOutput(self.movieOutput)

                self.session.commitConfiguration()
                self.didConfigureSession = true
                self.startSessionIfNeeded()
            } catch {
                DispatchQueue.main.async {
                    self.isReady = false
                    self.statusMessage = "Camera setup failed: \(error.localizedDescription)"
                }
            }
        }
    }

    private func startSessionIfNeeded() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            if !self.session.isRunning {
                self.session.startRunning()
            }
            DispatchQueue.main.async {
                self.isReady = true
                self.isSessionRunning = true
                self.statusMessage = "Camera ready."
            }
        }
    }

    private func applyRecordingFormat(_ format: RecordingFormat) {
        guard let videoConnection = movieOutput.connection(with: .video) else { return }

        if videoConnection.isVideoOrientationSupported {
            videoConnection.videoOrientation = format.captureOrientation
        }

        if videoConnection.isVideoMirroringSupported {
            videoConnection.isVideoMirrored = false
        }
    }

    private func beginDurationTimer() {
        recordingStartDate = Date()
        recordingDuration = 0
        durationTimer?.invalidate()
        durationTimer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            guard let self, let startDate = self.recordingStartDate else { return }
            self.recordingDuration = Date().timeIntervalSince(startDate)
        }
    }

    private func finishDurationTimer() {
        durationTimer?.invalidate()
        durationTimer = nil
    }

    private func presentSavePanel(for outputURL: URL) {
        let savePanel = NSSavePanel()
        savePanel.title = "Save Recording"
        savePanel.nameFieldStringValue = outputURL.lastPathComponent
        savePanel.allowedContentTypes = [.quickTimeMovie]
        savePanel.canCreateDirectories = true

        savePanel.begin { [weak self] response in
            guard let self else { return }

            guard response == .OK, let destinationURL = savePanel.url else {
                self.lastSavedURL = outputURL
                self.statusMessage = "Save canceled. The temporary recording is still available in the system temporary folder."
                return
            }

            do {
                if FileManager.default.fileExists(atPath: destinationURL.path) {
                    try FileManager.default.removeItem(at: destinationURL)
                }
                try FileManager.default.moveItem(at: outputURL, to: destinationURL)
                self.lastSavedURL = destinationURL
                self.statusMessage = "Recording saved to \(destinationURL.lastPathComponent)."
            } catch {
                self.lastSavedURL = outputURL
                self.statusMessage = "Recording save failed: \(error.localizedDescription)"
            }
        }
    }

    private static func timestamp() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HH-mm"
        return formatter.string(from: Date())
    }
}

extension CameraManager: AVCaptureFileOutputRecordingDelegate {
    func fileOutput(
        _ output: AVCaptureFileOutput,
        didStartRecordingTo fileURL: URL,
        from connections: [AVCaptureConnection]
    ) {
        DispatchQueue.main.async {
            self.isRecording = true
            self.statusMessage = "Recording..."
            self.beginDurationTimer()
        }
    }

    func fileOutput(
        _ output: AVCaptureFileOutput,
        didFinishRecordingTo outputFileURL: URL,
        from connections: [AVCaptureConnection],
        error: Error?
    ) {
        DispatchQueue.main.async {
            self.finishDurationTimer()
            self.isRecording = false

            if let error {
                self.lastSavedURL = outputFileURL
                self.statusMessage = "Recording failed: \(error.localizedDescription)"
                return
            }

            self.statusMessage = "Recording complete. Choose where to save it."
            self.presentSavePanel(for: outputFileURL)
        }
    }
}
