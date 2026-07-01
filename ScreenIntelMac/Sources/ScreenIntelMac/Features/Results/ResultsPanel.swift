import AppKit
import SwiftUI

/// The floating results window. Uses `.nonactivatingPanel` so it can become
/// key (to receive keyboard/mouse input) without activating the whole app —
/// the app the user was in before triggering capture stays frontmost.
final class ResultsPanel: NSPanel {
    init(viewModel: ResultsPanelViewModel) {
        super.init(
            contentRect: NSRect(origin: .zero, size: Layout.resultsPanelSize),
            styleMask: [.nonactivatingPanel, .titled, .fullSizeContentView, .resizable],
            backing: .buffered,
            defer: false
        )

        titleVisibility = .hidden
        titlebarAppearsTransparent = true
        isMovableByWindowBackground = true
        level = .floating
        hasShadow = true
        isOpaque = false
        backgroundColor = .clear
        isReleasedWhenClosed = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        standardWindowButton(.closeButton)?.isHidden = true
        standardWindowButton(.miniaturizeButton)?.isHidden = true
        standardWindowButton(.zoomButton)?.isHidden = true
        minSize = Layout.resultsPanelSize

        contentView = NSHostingView(
            rootView: ResultsPanelView(viewModel: viewModel)
                .clipShape(RoundedRectangle(cornerRadius: Layout.resultsPanelCornerRadius))
                .shadow(radius: 0)
        )
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}
