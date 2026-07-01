import AppKit

/// A borderless-window-filling `NSView` that dims its whole screen and lets
/// the user drag out a selection rectangle, punching a transparent hole so
/// the true screen colors show through inside the selection while the
/// surrounding area stays dimmed.
final class SelectionOverlayView: NSView {
    var onSelectionEnded: ((CGRect) -> Void)?
    var onCancel: (() -> Void)?

    private var dragStartPoint: CGPoint?
    private var currentSelectionRect: CGRect?

    override var isFlipped: Bool { false }
    override var acceptsFirstResponder: Bool { true }

    override func draw(_ dirtyRect: NSRect) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }

        context.setFillColor(NSColor.black.withAlphaComponent(0.35).cgColor)
        context.fill(bounds)

        guard let rect = currentSelectionRect else { return }

        // Punch a transparent hole: clearing this region removes the dim
        // fill (and the window's own backing alpha), revealing whatever is
        // actually on screen beneath this overlay window.
        context.clear(rect)

        context.setStrokeColor(NSColor.white.cgColor)
        context.setLineWidth(1.5)
        context.stroke(rect.insetBy(dx: 0.75, dy: 0.75))
    }

    override func mouseDown(with event: NSEvent) {
        window?.makeFirstResponder(self)
        let point = convert(event.locationInWindow, from: nil)
        dragStartPoint = point
        currentSelectionRect = CGRect(origin: point, size: .zero)
        needsDisplay = true
    }

    override func mouseDragged(with event: NSEvent) {
        guard let start = dragStartPoint else { return }
        let point = convert(event.locationInWindow, from: nil)
        currentSelectionRect = rect(from: start, to: point)
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        defer {
            dragStartPoint = nil
            currentSelectionRect = nil
            needsDisplay = true
        }
        guard let start = dragStartPoint else { return }
        let point = convert(event.locationInWindow, from: nil)
        let finalRect = rect(from: start, to: point)

        // Treat a negligible drag as a non-selection rather than a
        // near-zero-size capture request.
        guard finalRect.width > 2, finalRect.height > 2 else { return }
        onSelectionEnded?(finalRect)
    }

    override func keyDown(with event: NSEvent) {
        // kVK_Escape
        if event.keyCode == 53 {
            onCancel?()
        } else {
            super.keyDown(with: event)
        }
    }

    override func cancelOperation(_ sender: Any?) {
        onCancel?()
    }

    private func rect(from start: CGPoint, to end: CGPoint) -> CGRect {
        CGRect(
            x: min(start.x, end.x),
            y: min(start.y, end.y),
            width: abs(end.x - start.x),
            height: abs(end.y - start.y)
        )
    }
}
