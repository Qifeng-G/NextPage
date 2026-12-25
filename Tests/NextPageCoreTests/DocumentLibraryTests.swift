import XCTest
@testable import NextPageCore

final class DocumentLibraryTests: XCTestCase {
    private var libraryDirectory: URL!
    private var inputDirectory: URL!
    private var library: DocumentLibrary!

    override func setUp() {
        super.setUp()
        libraryDirectory = makeTempDirectory()
        inputDirectory = makeTempDirectory()
        library = DocumentLibrary(directory: libraryDirectory)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: libraryDirectory)
        try? FileManager.default.removeItem(at: inputDirectory)
        libraryDirectory = nil
        inputDirectory = nil
        library = nil
        super.tearDown()
    }

    func testImportValidPDF() throws {
        let url = writePDF(pages: 3, to: inputDirectory)
        let outcome = try library.importPDF(at: url)
        guard case .imported(let info) = outcome else {
            return XCTFail("expected first import")
        }
        XCTAssertEqual(info.pageCount, 3)
        XCTAssertEqual(info.displayName, "sample")
        XCTAssertEqual(library.documents.count, 1)
    }

    func testDedupeReusesEntryAndPreservesProgress() throws {
        let url = writePDF(pages: 3, to: inputDirectory, name: "song.pdf")
        let first = try library.importPDF(at: url)
        guard case .imported(let info) = first else {
            return XCTFail("expected first import")
        }
        library.recordPage(id: info.id, page: 2)

        let second = try library.importPDF(at: url)
        guard case .alreadyExists(let reused) = second else {
            return XCTFail("expected dedupe")
        }
        XCTAssertEqual(reused.id, info.id)
        XCTAssertEqual(reused.lastPageIndex, 2)
        XCTAssertEqual(library.documents.count, 1)
    }

    func testSameNameDifferentContentCreatesTwoEntries() throws {
        let dirA = inputDirectory.appendingPathComponent("a")
        let dirB = inputDirectory.appendingPathComponent("b")
        try FileManager.default.createDirectory(at: dirA, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: dirB, withIntermediateDirectories: true)
        _ = writePDF(pages: 1, to: dirA, name: "same.pdf")
        _ = writePDF(pages: 5, to: dirB, name: "same.pdf")

        _ = try library.importPDF(at: dirA.appendingPathComponent("same.pdf"))
        _ = try library.importPDF(at: dirB.appendingPathComponent("same.pdf"))
        XCTAssertEqual(library.documents.count, 2)
    }

    func testRejectsNonPDFData() throws {
        let url = inputDirectory.appendingPathComponent("fake.pdf")
        try Data("not a pdf".utf8).write(to: url)
        XCTAssertThrowsError(try library.importPDF(at: url))
        XCTAssertEqual(library.documents.count, 0)
    }

    func testDeleteRemovesFileAndMetadata() throws {
        let url = writePDF(pages: 2, to: inputDirectory)
        let outcome = try library.importPDF(at: url)
        guard case .imported(let info) = outcome else {
            return XCTFail("expected import")
        }
        let storedFile = library.fileURL(for: info)
        XCTAssertTrue(FileManager.default.fileExists(atPath: storedFile.path))

        try library.delete(id: info.id)
        XCTAssertEqual(library.documents.count, 0)
        XCTAssertFalse(FileManager.default.fileExists(atPath: storedFile.path))
        XCTAssertThrowsError(try library.delete(id: info.id))
    }

    func testPersistenceAcrossInstances() throws {
        let url = writePDF(pages: 4, to: inputDirectory)
        let outcome = try library.importPDF(at: url)
        guard case .imported(let info) = outcome else {
            return XCTFail("expected import")
        }

        let reloaded = DocumentLibrary(directory: libraryDirectory)
        XCTAssertEqual(reloaded.documents.count, 1)
        XCTAssertEqual(reloaded.document(id: info.id)?.pageCount, 4)
    }
}
