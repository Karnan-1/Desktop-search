import SwiftUI

struct TranslateTabView: View {
    @ObservedObject var viewModel: TranslateTabViewModel
    let targetLanguage: TranslationLanguage
    let onTranslate: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.controlSpacing) {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(nsColor: .textBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            switch viewModel.state {
            case .success:
                Button("Copy Translation") {
                    viewModel.copyTranslation()
                }
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)
            default:
                Button("Translate to \(targetLanguage.displayName)") {
                    onTranslate()
                }
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)
                .disabled(viewModel.state == .translating)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            VStack(spacing: Layout.controlSpacing) {
                Image(systemName: "character.bubble")
                    .font(.system(size: 24))
                    .foregroundStyle(.secondary)
                Text("Translate to \(targetLanguage.displayName) on demand.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
        case .translating:
            ProgressView()
                .controlSize(.large)
        case .success(let result):
            ScrollView {
                Text(result.translatedText)
                    .font(.body)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
            }
        case .failure(let message):
            VStack(spacing: Layout.controlSpacing) {
                Image(systemName: "exclamationmark.triangle")
                    .foregroundStyle(.orange)
                Text(message)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
        }
    }
}
