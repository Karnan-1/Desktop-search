import AppKit

/// A selection the user drew, expressed in AppKit's global screen coordinate
/// space, along with which physical display it was drawn on.
struct SelectedRegion {
    let globalRect: CGRect
    let screen: NSScreen
}

/// Presents a dimmed, borderless overlay window on every connected display
/// simultaneously and lets the user drag a selection rectangle on whichever
/// one they're on. Resolves the whole gesture as a single `async` call so
/// callers just do `if let region = await controller.presentSelection() { ... }`.
@MainActor
final class RegionSelectionController {
    private var windows: [SelectionOverlayWindow] = []
    private var keyMonitor: Any?
    private var continuation: CheckedContinuation<SelectedRegion?, Never>?
    private var isFinished = false

    func presentSelection() async -> SelectedRegion? {
        await withCheckedContinuation { continuation in
            self.continuation = continuation
            self.isFinished = false
            presentOverlays()
        }
    }

    private func presentOverlays() {
        let mouseLocation = NSEvent.mouseLocation
        let activeScreen = ScreenCoordinateConverter.screen(containing: mouseLocation) ?? NSScreen.screens.first

        for screen in NSScreen.screens {
            let window = SelectionOverlayWindow(screen: screen)
            window.onSelectionEnded = { [weak self] localRect in
                self?.finish(with: SelectedRegion(
                    globalRect: localRect.offsetBy(dx: screen.frame.origin.x, dy: screen.frame.origin.y),
                    screen: screen
                ))
            }
            window.onCancel = { [weak self] in
                self?.finish(with: nil)
            }
            window.orderFrontRegardless()
            windows.append(window)
        }

        NSApp.activate(ignoringOtherApps: true)
        if let activeScreen, let activeWindow = windows.first(where: { $0.screen == activeScreen }) {
            activeWindow.makeKey()
        }

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { [weak self] event in
            guard event.keyCode == 53 else { return event } // kVK_Escape
            self?.finish(with: nil)
            return nil
        }
    }

    private func finish(with region: SelectedRegion?) {
        guard !isFinished else { return }
        isFinished = true

        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
        }
        keyMonitor = nil

        windows.forEach { $0.orderOut(nil) }
        windows.removeAll()

        continuation?.resume(returning: region)
        continuation = nil
    }
}
