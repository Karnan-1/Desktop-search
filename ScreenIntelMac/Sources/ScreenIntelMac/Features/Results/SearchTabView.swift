import SwiftUI

struct SearchTabView: View {
    let recognizedText: String
    let onSearch: () -> Void

    var body: some View {
        VStack(spacing: Layout.controlSpacing) {
            Spacer()
            Image(systemName: "magnifyingglass")
                .font(.system(size: 28))
                .foregroundStyle(.secondary)
            Text(recognizedText)
                .font(.callout)
                .foregroundStyle(.secondary)
                .lineLimit(3)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Spacer()
            Button("Search in Browser") {
                onSearch()
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical)
    }
}
