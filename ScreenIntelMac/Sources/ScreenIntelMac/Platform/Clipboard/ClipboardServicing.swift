import AppKit

protocol ClipboardServicing {
    func copy(text: String)
    func copy(image: NSImage)
}

/// `NSPasteboard`-backed clipboard implementation.
final class SystemClipboard: ClipboardServicing {
    func copy(text: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }

    func copy(image: NSImage) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.writeObjects([image])
    }
}
