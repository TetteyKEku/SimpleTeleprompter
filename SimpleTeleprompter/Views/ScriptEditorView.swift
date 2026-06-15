import SwiftUI
import UniformTypeIdentifiers

struct ScriptEditorView: View {
    @Binding var script: String
    @ObservedObject var preferences: AppPreferences
    @State private var exportError: String?
    @FocusState private var isEditorFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Script")
                    .font(.title3.weight(.semibold))
                Spacer()
                Text("\(wordCount) words")
                    .font(.callout.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            TextEditor(text: $script)
                .font(.system(size: preferences.scriptFontSize, weight: .regular, design: .default))
                .multilineTextAlignment(preferences.alignment.textAlignment)
                .scrollContentBackground(.hidden)
                .focused($isEditorFocused)
                .padding(12)
                .background(.background)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .frame(minHeight: 260, maxHeight: .infinity, alignment: .topLeading)
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.secondary.opacity(0.18))
                }
                .overlay(alignment: .topLeading) {
                    if script.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text("Paste or type your script here.")
                            .foregroundStyle(.tertiary)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 18)
                            .allowsHitTesting(false)
                    }
                }
                .onTapGesture {
                    isEditorFocused = true
                }

            HStack(spacing: 8) {
                Button("Clear") { script = "" }
                    .disabled(script.isEmpty)

                Button("Sample") { script = SampleScript.text }

                Button("Save .txt", action: saveScript)
                    .disabled(script.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Editor font")
                    Spacer()
                    Text("\(Int(preferences.scriptFontSize))pt")
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                Slider(value: $preferences.scriptFontSize, in: 14...30)
            }

            SettingsView(preferences: preferences)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding(20)
        .onAppear {
            DispatchQueue.main.async {
                isEditorFocused = true
            }
        }
        .alert(
            "Script Export Failed",
            isPresented: Binding(
                get: { exportError != nil },
                set: { if !$0 { exportError = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(exportError ?? "")
        }
    }

    private var wordCount: Int {
        script
            .split { $0.isWhitespace || $0.isNewline }
            .count
    }

    private func saveScript() {
        let panel = NSSavePanel()
        panel.title = "Save Script"
        panel.nameFieldStringValue = "SimpleTeleprompter_Script.txt"
        panel.allowedContentTypes = [.plainText]
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let url = panel.url else { return }

        do {
            try script.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            exportError = error.localizedDescription
        }
    }
}
