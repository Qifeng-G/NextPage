import Foundation
import SwiftUI
import NextPageCore

@MainActor
final class AppModel: ObservableObject {
    let library: DocumentLibrary
    let settings: SettingsStore
    let faceSource: ARKitFaceSignalSource
    let viewer: ViewerModel

    @Published private(set) var documents: [DocumentInfo] = []
    @Published var toast: String?
    @Published var importError: String?
    @Published var showSettings = false

    init() {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let libraryDirectory = documentsDirectory.appendingPathComponent("Library", isDirectory: true)
        library = DocumentLibrary(directory: libraryDirectory)
        settings = SettingsStore()
        faceSource = ARKitFaceSignalSource()
        viewer = ViewerModel(library: library, settings: settings, source: faceSource)
        refreshDocuments()
    }

    var hasOpenDocument: Bool { viewer.currentDocument != nil }

    func refreshDocuments() {
        documents = library.documents
    }

    func open(_ document: DocumentInfo) {
        viewer.open(document)
    }

    func closeViewer() {
        viewer.close()
    }

    func importPDF(from url: URL) {
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }

        do {
            switch try library.importPDF(at: url) {
            case .imported(let info):
                refreshDocuments()
                open(info)
            case .alreadyExists(let info):
                refreshDocuments()
                open(info)
                toast = "已存在，已为你打开"
            }
        } catch {
            importError = "无法导入：请选择有效且未加密的 PDF 文件"
        }
    }

    func delete(_ document: DocumentInfo) {
        try? library.delete(id: document.id)
        refreshDocuments()
    }

    func restoreDefaults() {
        settings.resetToDefaults()
        viewer.setPuckerThreshold(settings.puckerThreshold)
        viewer.setYawThreshold(settings.yawThreshold)
        viewer.setHeadTurnEnabled(settings.headTurnEnabled)
        viewer.setGestureEnabled(settings.gestureEnabled)
    }
}
