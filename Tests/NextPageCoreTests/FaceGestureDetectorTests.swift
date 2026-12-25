import XCTest
@testable import NextPageCore

final class FaceGestureDetectorTests: XCTestCase {
    private func tracked(_ t: Double, pucker: Double = 0, yaw: Double = 0) -> FaceSignal {
        .tracked(t, pucker: pucker, headYaw: yaw)
    }

    func testBelowThresholdDoesNotFire() {
        var detector = FaceGestureDetector()
        for frame in 0..<20 {
            XCTAssertNil(detector.process(tracked(Double(frame) / 60, pucker: 0.3)))
        }
    }

    func testPuckerHeldFiresOnce() {
        var detector = FaceGestureDetector()
        var fired: [GestureIntent] = []
        for frame in 0..<30 {
            if let intent = detector.process(tracked(Double(frame) / 60, pucker: 0.8)) {
                fired.append(intent)
            }
        }
        XCTAssertEqual(fired, [.nextPage])
    }

    func testSustainedPuckerOnlyFiresOnce() {
        var detector = FaceGestureDetector()
        var fired: [GestureIntent] = []
        for frame in 0..<180 {
            if let intent = detector.process(tracked(Double(frame) / 60, pucker: 0.8)) {
                fired.append(intent)
            }
        }
        XCTAssertEqual(fired, [.nextPage])
    }

    func testSingleSpikeDoesNotFire() {
        var detector = FaceGestureDetector()
        var fired: [GestureIntent] = []
        for frame in 0..<20 {
            let pucker = frame == 5 ? 0.9 : 0.1
            if let intent = detector.process(tracked(Double(frame) / 60, pucker: pucker)) {
                fired.append(intent)
            }
        }
        XCTAssertTrue(fired.isEmpty)
    }

    func testReleaseThenCooldownAllowsRefire() {
        var detector = FaceGestureDetector()
        var fired: [GestureIntent] = []
        for frame in 0..<60 {
            if let intent = detector.process(tracked(Double(frame) / 60, pucker: 0.8)) {
                fired.append(intent)
            }
        }
        for frame in 60..<144 {
            _ = detector.process(tracked(Double(frame) / 60, pucker: 0.0))
        }
        for frame in 144..<180 {
            if let intent = detector.process(tracked(Double(frame) / 60, pucker: 0.8)) {
                fired.append(intent)
            }
        }
        XCTAssertEqual(fired, [.nextPage, .nextPage])
    }

    func testGapResetsHolding() {
        var detector = FaceGestureDetector()
        var fired: [GestureIntent] = []
        for frame in 0..<4 {
            _ = detector.process(tracked(Double(frame) / 60, pucker: 0.8))
        }
        for frame in 0..<4 {
            if let intent = detector.process(tracked(1.0 + Double(frame) / 60, pucker: 0.8)) {
                fired.append(intent)
            }
        }
        XCTAssertTrue(fired.isEmpty)
        for frame in 4..<16 {
            if let intent = detector.process(tracked(1.0 + Double(frame) / 60, pucker: 0.8)) {
                fired.append(intent)
            }
        }
        XCTAssertEqual(fired, [.nextPage])
    }

    func testNoFaceResetsAllChannels() {
        var detector = FaceGestureDetector()
        var fired: [GestureIntent] = []
        for frame in 0..<3 {
            _ = detector.process(tracked(Double(frame) / 60, pucker: 0.8))
        }
        _ = detector.process(.noFace(0.1))
        for frame in 0..<20 {
            if let intent = detector.process(tracked(1.0 + Double(frame) / 60, pucker: 0.8)) {
                fired.append(intent)
            }
        }
        XCTAssertEqual(fired, [.nextPage])
    }

    func testHeadLeftTurnsPrevious() {
        var detector = FaceGestureDetector()
        var fired: [GestureIntent] = []
        for frame in 0..<20 {
            if let intent = detector.process(tracked(Double(frame) / 60, yaw: -30)) {
                fired.append(intent)
            }
        }
        XCTAssertEqual(fired, [.previousPage])
    }

    func testHeadRightTurnsNext() {
        var detector = FaceGestureDetector()
        var fired: [GestureIntent] = []
        for frame in 0..<20 {
            if let intent = detector.process(tracked(Double(frame) / 60, yaw: 30)) {
                fired.append(intent)
            }
        }
        XCTAssertEqual(fired, [.nextPage])
    }

    func testHeadBelowAngleDoesNotFire() {
        var detector = FaceGestureDetector()
        var fired: [GestureIntent] = []
        for frame in 0..<20 {
            if let intent = detector.process(tracked(Double(frame) / 60, yaw: -20)) {
                fired.append(intent)
            }
        }
        XCTAssertTrue(fired.isEmpty)
    }

    func testSharedCooldownBlocksDoubleTurn() {
        var detector = FaceGestureDetector()
        var fired: [GestureIntent] = []
        for frame in 0..<30 {
            if let intent = detector.process(tracked(Double(frame) / 60, pucker: 0.8)) {
                fired.append(intent)
            }
        }
        for frame in 30..<72 {
            if let intent = detector.process(tracked(Double(frame) / 60, yaw: 30)) {
                fired.append(intent)
            }
        }
        XCTAssertEqual(fired, [.nextPage])
    }

    func testUpdateParametersResetsMidHold() {
        var detector = FaceGestureDetector()
        var fired: [GestureIntent] = []
        for frame in 0..<5 {
            _ = detector.process(tracked(Double(frame) / 60, pucker: 0.8))
        }
        detector.updateParameters(GestureParameters.default)
        for frame in 5..<10 {
            if let intent = detector.process(tracked(Double(frame) / 60, pucker: 0.8)) {
                fired.append(intent)
            }
        }
        XCTAssertTrue(fired.isEmpty)
    }
}
