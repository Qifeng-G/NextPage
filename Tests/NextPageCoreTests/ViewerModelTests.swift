import XCTest
@testable import NextPageCore

final class ViewerModelTests: XCTestCase {
    private var libraryDirectory: URL!
    private var inputDirectory: URL!
    private var library: DocumentLibrary!
    private var settings: SettingsStore!
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var source: SimulatedFaceSignalSource!
    private var model: ViewerModel!

    override func setUp() {
        super.setUp()
        libraryDirectory = makeTempDirectory()
        inputDirectory = makeTempDirectory()
        library = DocumentLibrary(directory: libraryDirectory)
        let isolated = makeIsolatedSettings()
        settings = isolated.store
        suiteName = isolated.suiteName
        defaults = UserDefaults(suiteName: suiteName)
        source = SimulatedFaceSignalSource()
        model = ViewerModel(library: library, settings: settings, source: source)
    }

    override func tearDown() {
        if let suiteName = suiteName {
            UserDefaults(suiteName: suiteName)?.removePersistentDomain(forName: suiteName)
        }
        try? FileManager.default.removeItem(at: libraryDirectory)
        try? FileManager.default.removeItem(at: inputDirectory)
        libraryDirectory = nil
        inputDirectory = nil
        library = nil
        settings = nil
        source = nil
        model = nil
        super.tearDown()
    }

    @discardableResult
    private func makeDocument(pages: Int) throws -> DocumentInfo {
        let url = writePDF(pages: pages, to: inputDirectory, name: "doc-\(UUID().uuidString).pdf")
        switch try library.importPDF(at: url) {
        case .imported(let info): return info
        case .alreadyExists(let info): return info
        }
    }

    func testOpenLoadsPageCountAndRestoresLastPage() throws {
        let doc = try makeDocument(pages: 5)
        library.recordPage(id: doc.id, page: 3)
        let updated = library.document(id: doc.id)!
        model.open(updated)
        XCTAssertEqual(model.pageCount, 5)
        XCTAssertEqual(model.pageIndex, 3)
    }

    func testNextAndPreviousClampAtBoundaries() throws {
        let doc = try makeDocument(pages: 3)
        model.open(doc)
        model.previousPage()
        XCTAssertEqual(model.pageIndex, 0)
        XCTAssertEqual(model.toast, "已是第一页")
        model.nextPage()
        XCTAssertEqual(model.pageIndex, 1)
        model.jump(toPage: 2)
        model.nextPage()
        XCTAssertEqual(model.pageIndex, 2)
        XCTAssertEqual(model.toast, "已是最后一页")
    }

    func testGestureDisabledDoesNotTurn() throws {
        let doc = try makeDocument(pages: 3)
        model.open(doc)
        for frame in 0..<30 {
            source.emit(.tracked(Double(frame) / 60, pucker: 0.8, headYaw: 0))
        }
        XCTAssertEqual(model.pageIndex, 0)
    }

    func testPuckerTurnsNextPage() throws {
        let doc = try makeDocument(pages: 3)
        model.open(doc)
        model.setGestureEnabled(true)
        for frame in 0..<30 {
            source.emit(.tracked(Double(frame) / 60, pucker: 0.8, headYaw: 0))
        }
        XCTAssertEqual(model.pageIndex, 1)
    }

    func testHeadLeftTurnsPreviousPage() throws {
        let doc = try makeDocument(pages: 3)
        model.open(doc)
        model.jump(toPage: 2)
        model.setGestureEnabled(true)
        for frame in 0..<20 {
            source.emit(.tracked(Double(frame) / 60, pucker: 0, headYaw: -30))
        }
        XCTAssertEqual(model.pageIndex, 1)
    }

    func testHeadRightTurnsNextPage() throws {
        let doc = try makeDocument(pages: 3)
        model.open(doc)
        model.setGestureEnabled(true)
        for frame in 0..<20 {
            source.emit(.tracked(Double(frame) / 60, pucker: 0, headYaw: 30))
        }
        XCTAssertEqual(model.pageIndex, 1)
    }

    func testHeadTurnDisabledStillAllowsPucker() throws {
        let doc = try makeDocument(pages: 3)
        model.open(doc)
        model.setHeadTurnEnabled(false)
        model.setGestureEnabled(true)
        for frame in 0..<20 {
            source.emit(.tracked(Double(frame) / 60, pucker: 0, headYaw: -30))
        }
        XCTAssertEqual(model.pageIndex, 0)
        for frame in 0..<30 {
            source.emit(.tracked(1.0 + Double(frame) / 60, pucker: 0.8, headYaw: 0))
        }
        XCTAssertEqual(model.pageIndex, 1)
    }

    func testThresholdPersistsAcrossStoreReload() throws {
        model.setPuckerThreshold(0.65)
        XCTAssertEqual(settings.puckerThreshold, 0.65)
        let reloaded = SettingsStore(defaults: defaults)
        XCTAssertEqual(reloaded.puckerThreshold, 0.65)
    }

    func testLastPageGestureOnlyShowsToast() throws {
        let doc = try makeDocument(pages: 1)
        model.open(doc)
        model.setGestureEnabled(true)
        for frame in 0..<30 {
            source.emit(.tracked(Double(frame) / 60, pucker: 0.8, headYaw: 0))
        }
        XCTAssertEqual(model.pageIndex, 0)
        XCTAssertEqual(model.toast, "已是最后一页")
    }
}
