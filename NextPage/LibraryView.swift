import SwiftUI
import UniformTypeIdentifiers
import NextPageCore

struct LibraryView: View {
    @EnvironmentObject private var model: AppModel
    @State private var showImporter = false

    var body: some View {
        NavigationStack {
            Group {
                if model.documents.isEmpty {
                    emptyState
                } else {
                    documentList
                }
            }
            .navigationTitle("Next Page")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showImporter = true
                    } label: {
                        Label("导入 PDF", systemImage: "plus")
                    }
                }
                ToolbarItem(placement: .secondaryAction) {
                    Button {
                        model.showSettings = true
                    } label: {
                        Label("设置", systemImage: "gearshape")
                    }
                }
            }
            .fileImporter(isPresented: $showImporter,
                          allowedContentTypes: [.pdf],
                          allowsMultipleSelection: false) { result in
                if case .success(let urls) = result, let url = urls.first {
                    model.importPDF(from: url)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: DesignTokens.Space.l) {
            Image(systemName: "music.note.list")
                .font(.system(size: 48))
                .foregroundStyle(DesignTokens.Palette.textSecondary)
            Text("还没有乐谱")
                .font(DesignTokens.Typography.pageTitle)
                .foregroundStyle(DesignTokens.Palette.textPrimary)
            Text("点右上角「+」导入一份 PDF 乐谱")
                .font(DesignTokens.Typography.body)
                .foregroundStyle(DesignTokens.Palette.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DesignTokens.Palette.bgPrimary)
    }

    private var documentList: some View {
        List {
            ForEach(model.documents) { document in
                Button {
                    model.open(document)
                } label: {
                    row(for: document)
                }
                .buttonStyle(.plain)
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        model.delete(document)
                    } label: {
                        Label("删除", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func row(for document: DocumentInfo) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Space.xs) {
            Text(document.displayName)
                .font(DesignTokens.Typography.body)
                .foregroundStyle(DesignTokens.Palette.textPrimary)
                .lineLimit(2)
            Text("\(document.pageCount) 页 · 上次看到第 \(document.lastPageIndex + 1) 页")
                .font(DesignTokens.Typography.caption)
                .foregroundStyle(DesignTokens.Palette.textSecondary)
        }
        .padding(.vertical, DesignTokens.Space.xs)
    }
}
