import SwiftUI

/// Shared shell for the "dead-end-free" states: an icon, a message, and one
/// or two clear next actions.
struct MessageStateView: View {
    let systemImage: String
    let title: String
    let message: String
    let primaryActionTitle: String?
    let primaryAction: (() -> Void)?
    let secondaryActionTitle: String?
    let secondaryAction: (() -> Void)?

    init(
        systemImage: String,
        title: String,
        message: String,
        primaryActionTitle: String? = nil,
        primaryAction: (() -> Void)? = nil,
        secondaryActionTitle: String? = nil,
        secondaryAction: (() -> Void)? = nil
    ) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
        self.primaryActionTitle = primaryActionTitle
        self.primaryAction = primaryAction
        self.secondaryActionTitle = secondaryActionTitle
        self.secondaryAction = secondaryAction
    }

    var body: some View {
        VStack(spacing: Layout.controlSpacing) {
            Spacer()
            Image(systemName: systemImage)
                .font(.system(size: 32))
                .foregroundStyle(.secondary)
            Text(title)
                .font(.headline)
            Text(message)
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if let primaryActionTitle, let primaryAction {
                Button(primaryActionTitle, action: primaryAction)
                    .buttonStyle(.borderedProminent)
                    .padding(.top, Layout.controlSpacing)
            }
            if let secondaryActionTitle, let secondaryAction {
                Button(secondaryActionTitle, action: secondaryAction)
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(Layout.panelPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ProcessingStateView: View {
    var body: some View {
        VStack(spacing: Layout.controlSpacing) {
            Spacer()
            ProgressView()
                .controlSize(.large)
            Text("Reading text…")
                .font(.callout)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct NoTextFoundStateView: View {
    let onRecapture: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        MessageStateView(
            systemImage: "doc.text.magnifyingglass",
            title: "No text found",
            message: "This region didn't contain any recognizable text. Try selecting a tighter area around the text.",
            primaryActionTitle: "Capture Again",
            primaryAction: onRecapture,
            secondaryActionTitle: "Dismiss",
            secondaryAction: onDismiss
        )
    }
}

struct PermissionDeniedStateView: View {
    let onOpenSettings: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        MessageStateView(
            systemImage: "lock.shield",
            title: "Screen Recording permission required",
            message: "ScreenIntelMac needs Screen Recording access to capture your screen. Grant it in System Settings, then try again.",
            primaryActionTitle: "Open System Settings",
            primaryAction: onOpenSettings,
            secondaryActionTitle: "Dismiss",
            secondaryAction: onDismiss
        )
    }
}

struct ErrorStateView: View {
    let message: String
    let onRetry: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        MessageStateView(
            systemImage: "exclamationmark.triangle",
            title: "Something went wrong",
            message: message,
            primaryActionTitle: "Try Again",
            primaryAction: onRetry,
            secondaryActionTitle: "Dismiss",
            secondaryAction: onDismiss
        )
    }
}

struct LowConfidenceBanner: View {
    let onRecapture: () -> Void

    var body: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text("Low-confidence result — this text may not be accurate.")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Button("Recapture", action: onRecapture)
                .font(.caption)
                .buttonStyle(.plain)
                .foregroundStyle(.accentColor)
        }
        .padding(8)
        .background(Color.orange.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
