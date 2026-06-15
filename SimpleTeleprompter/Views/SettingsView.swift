import SwiftUI

struct SettingsView: View {
    @ObservedObject var preferences: AppPreferences

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            GroupBox("Prompter") {
                VStack(alignment: .leading, spacing: 12) {
                    sliderRow(
                        title: "Prompt font",
                        value: $preferences.promptFontSize,
                        range: 28...78,
                        suffix: "pt"
                    )

                    sliderRow(
                        title: "Scroll speed",
                        value: $preferences.scrollSpeed,
                        range: 12...120,
                        suffix: "px/s"
                    )

                    Toggle("Eye contact guide", isOn: $preferences.eyeContactGuideEnabled)

                    percentageSliderRow(
                        title: "Eye line",
                        value: $preferences.eyeLinePosition,
                        range: 0.18...0.62
                    )

                    Picker("Alignment", selection: $preferences.alignment) {
                        ForEach(ScriptAlignment.allCases) { alignment in
                            Text(alignment.label).tag(alignment)
                        }
                    }
                    .pickerStyle(.segmented)

                    Toggle("Mirror mode", isOn: $preferences.mirrorMode)
                }
                .padding(.top, 4)
            }

            GroupBox("Light") {
                VStack(alignment: .leading, spacing: 12) {
                    Toggle("Soft light", isOn: $preferences.lightEnabled)
                    sliderRow(
                        title: "Intensity",
                        value: $preferences.lightIntensity,
                        range: 0.1...1.0,
                        suffix: ""
                    )
                    .disabled(!preferences.lightEnabled)
                }
                .padding(.top, 4)
            }
        }
    }

    private func sliderRow(
        title: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        suffix: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                Text("\(Int(value.wrappedValue))\(suffix)")
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Slider(value: value, in: range)
        }
    }

    private func percentageSliderRow(
        title: String,
        value: Binding<Double>,
        range: ClosedRange<Double>
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                Text("\(Int(value.wrappedValue * 100))%")
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Slider(value: value, in: range)
        }
    }
}
