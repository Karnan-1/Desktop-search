import AppKit

/// A borderless, transparent, always-on-top window covering exactly one
/// `NSScreen`, used to dim that display during region selection.
///
/// Borderless windows don't become key by default, which would prevent our
/// overlay view from receiving mouse/keyboard events; `canBecomeKey` is
/// overridden so drag-select and Escape-to-cancel work.
final class SelectionOverlayWindow: NSWindow {
    let screen: NSScreen
    private let overlayView: SelectionOverlayView

    var onSelectionEnded: ((CGRect) -> Void)? {
        get { overlayView.onSelectionEnded }
        set { overlayView.onSelectionEnded = newValue }
    }

    var onCancel: (() -> Void)? {
        get { overlayView.onCancel }
        set { overlayView.onCancel = newValue }
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    init(screen: NSScreen) {
        self.screen = screen
        self.overlayView = SelectionOverlayView(frame: NSRect(origin: .zero, size: screen.frame.size))

        super.init(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false,
            screen: screen
        )

        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = false
        level = .screenSaver
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        isReleasedWhenClosed = false
        contentView = overlayView
    }
}
