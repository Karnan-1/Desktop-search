import SwiftUI

struct HistoryWindowView: View {
    @ObservedObject var viewModel: HistoryViewModel

    var body: some View {
        Group {
            if viewModel.records.isEmpty {
                emptyState
            } else {
                List {
                    ForEach(viewModel.records) { record in
                        HistoryRowView(
                            record: record,
                            onCopy: { viewModel.copyText(of: record) },
                            onDelete: { viewModel.delete(record) }
                        )
                    }
                }
                .listStyle(.inset)
            }
        }
        .frame(minWidth: 420, minHeight: 320)
        .navigationTitle("History")
        .onAppear { viewModel.reload() }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "clock")
                .font(.system(size: 32))
                .foregroundStyle(.secondary)
            Text("No captures yet")
                .font(.headline)
            Text("Captures you take will show up here.")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct HistoryRowView: View {
    let record: CaptureRecord
    let onCopy: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(record.recognizedText)
                    .font(.body)
                    .lineLimit(2)
                    .truncationMode(.tail)
                HStack(spacing: 8) {
                    Text(record.timestamp, style: .date)
                    Text(record.timestamp, style: .time)
                    if let source = record.detectedSourceLanguage {
                        Text("· \(source.uppercased())")
                    }
                    if let target = record.targetLanguage {
                        Text("→ \(target.uppercased())")
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer()
            Button(action: onCopy) {
                Image(systemName: "doc.on.doc")
            }
            .buttonStyle(.borderless)
            .help("Copy text")
            Button(role: .destructive, action: onDelete) {
                Image(systemName: "trash")
            }
            .buttonStyle(.borderless)
            .help("Delete")
        }
        .padding(.vertical, 4)
    }
}
