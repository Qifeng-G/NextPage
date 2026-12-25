import Foundation

public enum FacePresence: Equatable {
    case tracked
    case noFace
    case unavailable
}

public enum GestureIntent: Equatable {
    case nextPage
    case previousPage
}

/// A single face-tracking sample. `pucker` is the ARKit `mouthPucker` coefficient (0...1);
/// `headYaw` is the head yaw in degrees (positive = turning right, negative = left).
public struct FaceSignal: Equatable {
    public let timestamp: TimeInterval
    public let presence: FacePresence
    public let pucker: Double?
    public let headYaw: Double?

    public init(timestamp: TimeInterval,
                presence: FacePresence,
                pucker: Double? = nil,
                headYaw: Double? = nil) {
        self.timestamp = timestamp
        self.presence = presence
        self.pucker = pucker
        self.headYaw = headYaw
    }

    public static func tracked(_ timestamp: TimeInterval, pucker: Double, headYaw: Double) -> FaceSignal {
        FaceSignal(timestamp: timestamp, presence: .tracked, pucker: pucker, headYaw: headYaw)
    }
    public static func noFace(_ timestamp: TimeInterval) -> FaceSignal {
        FaceSignal(timestamp: timestamp, presence: .noFace)
    }
    public static func unavailable(_ timestamp: TimeInterval) -> FaceSignal {
        FaceSignal(timestamp: timestamp, presence: .unavailable)
    }
}

/// Abstract source of face signals. Real device uses ARKit; tests and Simulator use a simulated source.
public protocol FaceSignalSource: AnyObject {
    var onSignal: ((FaceSignal) -> Void)? { get set }
    func start()
    func stop()
    func reset()
}

public final class SimulatedFaceSignalSource: FaceSignalSource {
    public var onSignal: ((FaceSignal) -> Void)?
    public private(set) var isRunning = false

    public init() {}

    public func start() { isRunning = true }
    public func stop() { isRunning = false }
    public func reset() {}

    public func emit(_ signal: FaceSignal) {
        onSignal?(signal)
    }
}

public enum TrackingStatus: Equatable {
    case off
    case searching
    case tracking
    case noFace
    case noPermission
    case unsupported
}
