import AppKit

/// Owns the lifecycle of the floating `ResultsPanel`: positions it near the
/// capture location, and wires up Escape / click-outside dismissal without
/// disrupting whatever app was frontmost before capture.
@MainActor
final class ResultsPanelController {
    private var panel: ResultsPanel?
    private var localClickMonitor: Any?
    private var globalClickMonitor: Any?
    private var keyMonitor: Any?

    private let viewModel: ResultsPanelViewModel

    /// Fired once the panel has actually been torn down, regardless of what
    /// triggered it (a state view's "Dismiss" button, Escape, or a
    /// click outside). Owners (e.g. the capture coordinator) should observe
    /// this rather than `viewModel.onDismiss`, which only represents the
    /// *intent* to dismiss and is already claimed by this controller.
    var onDidDismiss: (() -> Void)?

    init(viewModel: ResultsPanelViewModel) {
        self.viewModel = viewModel
        viewModel.onDismiss = { [weak self] in self?.dismiss() }
    }

    /// Presents the panel anchored near `globalPoint` (AppKit global screen
    /// coordinates), clamped to stay on-screen.
    func present(near globalPoint: CGPoint) {
        dismiss()

        let panel = ResultsPanel(viewModel: viewModel)
        panel.setFrameOrigin(clampedOrigin(near: globalPoint))
        panel.orderFrontRegardless()
        panel.makeKey()
        self.panel = panel

        installMonitors()
    }

    func dismiss() {
        guard panel != nil else { return }
        removeMonitors()
        panel?.orderOut(nil)
        panel = nil
        onDidDismiss?()
    }

    private func clampedOrigin(near point: CGPoint) -> CGPoint {
        let size = Layout.resultsPanelSize
        let screen = ScreenCoordinateConverter.screen(containing: point) ?? NSScreen.main ?? NSScreen.screens[0]
        let visible = screen.visibleFrame

        var origin = CGPoint(x: point.x + 12, y: point.y - size.height - 12)
        origin.x = min(max(origin.x, visible.minX), visible.maxX - size.width)
        origin.y = min(max(origin.y, visible.minY), visible.maxY - size.height)
        return origin
    }

    private func installMonitors() {
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { [weak self] event in
            guard event.keyCode == 53 else { return event } // kVK_Escape
            self?.dismiss()
            return nil
        }

        // Clicks inside our own app but outside the panel (e.g. the menu bar
        // extra, the history window) should dismiss the panel too.
        localClickMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
            guard let self, let panel = self.panel, event.window !== panel else { return event }
            self.dismiss()
            return event
        }

        // Clicks in any other app dismiss the panel without activating this app.
        globalClickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            self?.dismiss()
        }
    }

    private func removeMonitors() {
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        if let localClickMonitor { NSEvent.removeMonitor(localClickMonitor) }
        if let globalClickMonitor { NSEvent.removeMonitor(globalClickMonitor) }
        keyMonitor = nil
        localClickMonitor = nil
        globalClickMonitor = nil
    }
}
