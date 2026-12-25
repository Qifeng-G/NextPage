import Foundation
import PDFKit
import CryptoKit

public struct DocumentInfo: Codable, Identifiable, Equatable {
    public let id: UUID
    public var displayName: String
    public var pageCount: Int
    public let contentHash: String
    public let importedAt: Date
    public var lastOpenedAt: Date
    public var lastPageIndex: Int

    public init(id: UUID,
                displayName: String,
                pageCount: Int,
                contentHash: String,
                importedAt: Date,
                lastOpenedAt: Date,
                lastPageIndex: Int) {
        self.id = id
        self.displayName = displayName
        self.pageCount = pageCount
        self.contentHash = contentHash
        self.importedAt = importedAt
        self.lastOpenedAt = lastOpenedAt
        self.lastPageIndex = lastPageIndex
    }
}

public enum LibraryError: Error, Equatable {
    case encrypted
    case corrupt
    case copyFailed
    case missing
}

public enum ImportOutcome {
    case imported(DocumentInfo)
    case alreadyExists(DocumentInfo)
}

/// Local, sandboxed PDF library with JSON metadata persistence and SHA-256 content deduplication.
public final class DocumentLibrary {
    public let directory: URL
    private let fileManager: FileManager
    private var items: [DocumentInfo] = []

    private var metadataURL: URL { directory.appendingPathComponent("library.json") }

    public init(directory: URL, fileManager: FileManager = .default) {
        self.directory = directory
        self.fileManager = fileManager
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        load()
    }

    public var documents: [DocumentInfo] {
        items.sorted { $0.lastOpenedAt > $1.lastOpenedAt }
    }

    public func document(id: UUID) -> DocumentInfo? {
        items.first { $0.id == id }
    }

    public func fileURL(for document: DocumentInfo) -> URL {
        fileURL(forId: document.id)
    }

    private func fileURL(forId id: UUID) -> URL {
        directory.appendingPathComponent("\(id.uuidString).pdf")
    }

    @discardableResult
    public func importPDF(at sourceURL: URL, displayName: String? = nil) throws -> ImportOutcome {
        let data: Data
        do {
            data = try Data(contentsOf: sourceURL)
        } catch {
            throw LibraryError.copyFailed
        }

        guard let pdf = PDFDocument(data: data) else { throw LibraryError.corrupt }
        if pdf.isEncrypted { throw LibraryError.encrypted }
        guard pdf.pageCount > 0 else { throw LibraryError.corrupt }

        let hash = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        if let existing = items.first(where: { $0.contentHash == hash }) {
            return .alreadyExists(existing)
        }

        let id = UUID()
        let destination = fileURL(forId: id)
        do {
            try data.write(to: destination, options: .atomic)
        } catch {
            throw LibraryError.copyFailed
        }

        let now = Date()
        let info = DocumentInfo(
            id: id,
            displayName: displayName ?? sourceURL.deletingPathExtension().lastPathComponent,
            pageCount: pdf.pageCount,
            contentHash: hash,
            importedAt: now,
            lastOpenedAt: now,
            lastPageIndex: 0
        )
        items.append(info)
        save()
        return .imported(info)
    }

    public func delete(id: UUID) throws {
        guard let index = items.firstIndex(where: { $0.id == id }) else {
            throw LibraryError.missing
        }
        try? fileManager.removeItem(at: fileURL(forId: id))
        items.remove(at: index)
        save()
    }

    public func recordOpen(id: UUID) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items[index].lastOpenedAt = Date()
        save()
    }

    public func recordPage(id: UUID, page: Int) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items[index].lastPageIndex = max(0, page)
        save()
    }

    public func pageCount(for document: DocumentInfo) -> Int {
        PDFDocument(url: fileURL(for: document))?.pageCount ?? document.pageCount
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(items) else { return }
        try? data.write(to: metadataURL, options: .atomic)
    }

    private func load() {
        guard let data = try? Data(contentsOf: metadataURL),
              let decoded = try? JSONDecoder().decode([DocumentInfo].self, from: data) else {
            return
        }
        items = decoded
    }
}
