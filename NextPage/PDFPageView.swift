import SwiftUI
import PDFKit
import UIKit
import NextPageCore

struct PDFPageView: UIViewRepresentable {
    let document: PDFDocument
    @Binding var pageIndex: Int
    var onPageChanged: (Int) -> Void = { _ in }

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePage
        view.displayDirection = .vertical
        view.usePageViewController(false)
        view.backgroundColor = UIColor(DesignTokens.Palette.bgSecondary)
        view.pageBreakMargins = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        view.document = document
        view.delegate = context.coordinator
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document !== document {
            uiView.document = document
        }
        let clamped = min(max(pageIndex, 0), max(document.pageCount - 1, 0))
        if let page = document.page(at: clamped), uiView.currentPage !== page {
            uiView.go(to: page)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, PDFViewDelegate {
        let parent: PDFPageView

        init(_ parent: PDFPageView) {
            self.parent = parent
        }

        func pdfViewPageChanged(_ view: PDFView) {
            guard let page = view.currentPage, let document = view.document else { return }
            parent.onPageChanged(document.index(for: page))
        }
    }
}
