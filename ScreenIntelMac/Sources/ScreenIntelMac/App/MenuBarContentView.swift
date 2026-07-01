import SwiftUI

struct MenuBarContentView: View {
    let onCapture: () -> Void
    let onOpenHistory: () -> Void

    var body: some View {
        Button("Capture Screen") { onCapture() }
        Button("History") { onOpenHistory() }
        SettingsLink {
            Text("Preferences…")
        }
        Divider()
        Button("Quit") { NSApplication.shared.terminate(nil) }
    }
}
