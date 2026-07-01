import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel
    @State private var showClearConfirmation = false

    var body: some View {
        Form {
            Section("Translation") {
                Picker(
                    "Target language",
                    selection: Binding(
                        get: { viewModel.preferences.targetLanguageCode },
                        set: { viewModel.setTargetLanguage(code: $0) }
                    )
                ) {
                    ForEach(viewModel.availableLanguages) { language in
                        Text(language.displayName).tag(language.code)
                    }
                }

                SecureField(
                    "DeepL API key (fallback, optional)",
                    text: Binding(
                        get: { viewModel.preferences.deepLAPIKey ?? "" },
                        set: { viewModel.setDeepLAPIKey($0) }
                    )
                )
                Text("Only used on macOS versions below 15, where on-device translation isn't available.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("General") {
                Toggle(
                    "Launch at login",
                    isOn: Binding(
                        get: { viewModel.preferences.launchAtLogin },
                        set: { viewModel.setLaunchAtLogin($0) }
                    )
                )
            }

            Section("History") {
                Toggle(
                    "Save capture history",
                    isOn: Binding(
                        get: { viewModel.preferences.saveHistory },
                        set: { viewModel.setSaveHistory($0) }
                    )
                )
                Toggle(
                    "Retain captured images",
                    isOn: Binding(
                        get: { viewModel.preferences.retainCapturedImages },
                        set: { viewModel.setRetainCapturedImages($0) }
                    )
                )
                .disabled(!viewModel.preferences.saveHistory)

                Button("Clear History", role: .destructive) {
                    showClearConfirmation = true
                }
                .confirmationDialog(
                    "Clear all capture history?",
                    isPresented: $showClearConfirmation,
                    titleVisibility: .visible
                ) {
                    Button("Clear History", role: .destructive) {
                        viewModel.clearHistoryTapped()
                    }
                    Button("Cancel", role: .cancel) {}
                }
            }
        }
        .padding()
        .frame(width: 420)
    }
}
