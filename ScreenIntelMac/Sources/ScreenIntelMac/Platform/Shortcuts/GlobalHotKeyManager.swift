import Carbon.HIToolbox
import Foundation

/// Registers a system-wide keyboard shortcut that fires even while another
/// app is frontmost.
///
/// There is no modern AppKit/SwiftUI-native way to do this — a hotkey that
/// must work regardless of which app has focus still requires Carbon's
/// `RegisterEventHotKey` / `InstallEventHandler` pair. This class exists
/// solely to contain that legacy API behind a small Swift-friendly surface.
final class GlobalHotKeyManager {
    private var hotKeyRef: EventHotKeyRef?
    private var eventHandlerRef: EventHandlerRef?
    private var handler: (() -> Void)?

    private static let hotKeySignature: OSType = {
        var result: UInt32 = 0
        for scalar in "SCIN".unicodeScalars {
            result = (result << 8) + (scalar.value & 0xFF)
        }
        return result
    }()

    private static let hotKeyID = EventHotKeyID(signature: hotKeySignature, id: 1)

    /// Registers `binding` as the active global shortcut, replacing any
    /// previously registered binding, and invokes `handler` whenever it fires.
    func register(_ binding: ShortcutBinding, handler: @escaping () -> Void) {
        unregister()
        self.handler = handler

        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        InstallEventHandler(
            GetApplicationEventTarget(),
            globalHotKeyEventHandler,
            1,
            &eventType,
            Unmanaged.passUnretained(self).toOpaque(),
            &eventHandlerRef
        )

        RegisterEventHotKey(
            binding.keyCode,
            binding.modifierFlags,
            Self.hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
    }

    /// Unregisters the active shortcut, if any.
    func unregister() {
        if let hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
            self.hotKeyRef = nil
        }
        if let eventHandlerRef {
            RemoveEventHandler(eventHandlerRef)
            self.eventHandlerRef = nil
        }
        handler = nil
    }

    fileprivate func handleHotKeyPressed() {
        handler?()
    }

    deinit {
        unregister()
    }
}

/// C function pointer target for `InstallEventHandler`. Must be a
/// non-capturing top-level function; the `GlobalHotKeyManager` instance is
/// threaded through via the `userData` opaque pointer instead of a closure
/// capture.
private func globalHotKeyEventHandler(
    _ nextHandler: EventHandlerCallRef?,
    _ event: EventRef?,
    _ userData: UnsafeMutableRawPointer?
) -> OSStatus {
    guard let userData else { return noErr }
    let manager = Unmanaged<GlobalHotKeyManager>.fromOpaque(userData).takeUnretainedValue()
    manager.handleHotKeyPressed()
    return noErr
}
