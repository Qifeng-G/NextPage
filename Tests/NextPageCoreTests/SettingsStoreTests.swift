import XCTest
@testable import NextPageCore

final class SettingsStoreTests: XCTestCase {
    private var store: SettingsStore!
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        let isolated = makeIsolatedSettings()
        store = isolated.store
        suiteName = isolated.suiteName
    }

    override func tearDown() {
        if let suiteName = suiteName {
            UserDefaults(suiteName: suiteName)?.removePersistentDomain(forName: suiteName)
        }
        store = nil
        suiteName = nil
        super.tearDown()
    }

    func testDefaults() {
        XCTAssertEqual(store.puckerThreshold, 0.55, accuracy: 0.0001)
        XCTAssertEqual(store.yawThreshold, 25, accuracy: 0.0001)
        XCTAssertTrue(store.headTurnEnabled)
        XCTAssertFalse(store.gestureEnabled)
        XCTAssertNil(store.lastDocumentID)
    }

    func testSetAndGet() {
        store.puckerThreshold = 0.4
        store.yawThreshold = 35
        store.headTurnEnabled = false
        store.gestureEnabled = true
        store.lastDocumentID = "abc"
        XCTAssertEqual(store.puckerThreshold, 0.4, accuracy: 0.0001)
        XCTAssertEqual(store.yawThreshold, 35, accuracy: 0.0001)
        XCTAssertFalse(store.headTurnEnabled)
        XCTAssertTrue(store.gestureEnabled)
        XCTAssertEqual(store.lastDocumentID, "abc")
    }

    func testClamping() {
        store.puckerThreshold = 0.99
        XCTAssertEqual(store.puckerThreshold, 0.90, accuracy: 0.0001)
        store.puckerThreshold = 0.10
        XCTAssertEqual(store.puckerThreshold, 0.30, accuracy: 0.0001)
        store.yawThreshold = 5
        XCTAssertEqual(store.yawThreshold, 15, accuracy: 0.0001)
        store.yawThreshold = 80
        XCTAssertEqual(store.yawThreshold, 45, accuracy: 0.0001)
    }

    func testPresetAndReset() {
        store.applyPreset(.low)
        XCTAssertEqual(store.puckerThreshold, 0.70, accuracy: 0.0001)
        store.applyPreset(.high)
        XCTAssertEqual(store.puckerThreshold, 0.45, accuracy: 0.0001)
        store.resetToDefaults()
        XCTAssertEqual(store.puckerThreshold, 0.55, accuracy: 0.0001)
        XCTAssertEqual(store.yawThreshold, 25, accuracy: 0.0001)
        XCTAssertTrue(store.headTurnEnabled)
        XCTAssertFalse(store.gestureEnabled)
    }
}
