import CoreGraphics
import SwiftUI

/// A handful of shared layout and color constants, kept calm and minimal —
/// this app is meant to feel like a native system utility, not a branded product.
enum Layout {
    static let resultsPanelSize = CGSize(width: 380, height: 320)
    static let resultsPanelCornerRadius: CGFloat = 14
    static let panelPadding: CGFloat = 16
    static let controlSpacing: CGFloat = 8
    static let selectionBorderWidth: CGFloat = 1.5
}

enum Palette {
    static let dimOverlay = Color.black.opacity(0.35)
    static let selectionBorder = Color.white
    static let panelBackground = Color(nsColor: .windowBackgroundColor)
}
