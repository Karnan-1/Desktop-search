import SwiftUI

struct TextTabView: View {
    @ObservedObject var viewModel: ResultsPanelViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.controlSpacing) {
            ScrollView {
                Text(viewModel.recognizedText ?? "")
                    .font(.body)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
            }
            .background(Color(nsColor: .textBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Button(viewModel.didCopyText ? "Copied" : "Copy All") {
                viewModel.copyAllText()
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)
        }
    }
}
