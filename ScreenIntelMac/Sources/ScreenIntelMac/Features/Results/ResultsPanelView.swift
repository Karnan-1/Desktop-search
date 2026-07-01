import SwiftUI

struct ResultsPanelView: View {
    @ObservedObject var viewModel: ResultsPanelViewModel

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.showsTabs {
                tabBar
                Divider()
            }
            body(for: viewModel.state)
                .padding(Layout.panelPadding)
        }
        .frame(width: Layout.resultsPanelSize.width, height: Layout.resultsPanelSize.height)
        .background(Palette.panelBackground)
    }

    private var tabBar: some View {
        Picker("", selection: $viewModel.selectedTab) {
            Text("Text").tag(ResultsPanelViewModel.Tab.text)
            Text("Translate").tag(ResultsPanelViewModel.Tab.translate)
            Text("Search").tag(ResultsPanelViewModel.Tab.search)
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .padding(Layout.panelPadding)
        .padding(.bottom, 0)
    }

    @ViewBuilder
    private func body(for state: ResultsPanelState) -> some View {
        switch state {
        case .processing:
            ProcessingStateView()
        case .permissionDenied:
            PermissionDeniedStateView(onOpenSettings: viewModel.openScreenRecordingSettings, onDismiss: viewModel.dismiss)
        case .noTextFound:
            NoTextFoundStateView(onRecapture: viewModel.recapture, onDismiss: viewModel.dismiss)
        case .error(let message):
            ErrorStateView(message: message, onRetry: viewModel.recapture, onDismiss: viewModel.dismiss)
        case .success(let result), .lowConfidence(let result):
            resultContent(result: result, isLowConfidence: state == .lowConfidence(result))
        }
    }

    @ViewBuilder
    private func resultContent(result: OCRResult, isLowConfidence: Bool) -> some View {
        VStack(alignment: .leading, spacing: Layout.controlSpacing) {
            if isLowConfidence {
                LowConfidenceBanner(onRecapture: viewModel.recapture)
            }
            switch viewModel.selectedTab {
            case .text:
                TextTabView(viewModel: viewModel)
            case .translate:
                TranslateTabView(
                    viewModel: viewModel.translateViewModel,
                    targetLanguage: viewModel.targetLanguage,
                    onTranslate: { Task { await viewModel.translate() } }
                )
            case .search:
                SearchTabView(recognizedText: result.fullText, onSearch: viewModel.searchInBrowser)
            }
        }
    }
}
