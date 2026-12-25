import ARKit
import Foundation
import NextPageCore

final class ARKitFaceSignalSource: NSObject, FaceSignalSource {
    var onSignal: ((FaceSignal) -> Void)?

    private let session = ARSession()
    private var noFaceTimer: Timer?
    private var lastFaceWallTime: TimeInterval = 0

    override init() {
        super.init()
        session.delegate = self
    }

    func start() {
        guard ARFaceTrackingConfiguration.isSupported else {
            onSignal?(.unavailable(Date().timeIntervalSince1970))
            return
        }
        let configuration = ARFaceTrackingConfiguration()
        configuration.maximumNumberOfTrackedFaces = 1
        session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
        startNoFaceTimer()
    }

    func stop() {
        session.pause()
        noFaceTimer?.invalidate()
        noFaceTimer = nil
    }

    func reset() {}

    private func startNoFaceTimer() {
        noFaceTimer?.invalidate()
        noFaceTimer = Timer.scheduledTimer(withTimeInterval: 0.6, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let now = Date().timeIntervalSince1970
            if now - self.lastFaceWallTime > 0.5 {
                self.onSignal?(.noFace(now))
            }
        }
    }

    private static func headYawDegrees(_ transform: simd_float4x4) -> Double {
        let columns = transform.columns
        let rotation = simd_float3x3(columns: (
            simd_float3(columns.0.x, columns.0.y, columns.0.z),
            simd_float3(columns.1.x, columns.1.y, columns.1.z),
            simd_float3(columns.2.x, columns.2.y, columns.2.z)
        ))
        let quaternion = simd_quatf(rotation)
        // Yaw (rotation about Y); the sign convention is verified on-device during calibration.
        let yaw = atan2(
            2 * (quaternion.real * quaternion.imag.y + quaternion.imag.x * quaternion.imag.z),
            1 - 2 * (quaternion.imag.y * quaternion.imag.y + quaternion.imag.z * quaternion.imag.z)
        )
        return Double(yaw) * 180 / Double.pi
    }
}

extension ARKitFaceSignalSource: ARSessionDelegate {
    func session(_ session: ARSession, didUpdate frame: ARFrame) {
        for case let face as ARFaceAnchor in frame.anchors {
            let pucker = face.blendShapes[.mouthPucker]?.doubleValue ?? 0
            let yaw = Self.headYawDegrees(face.transform)
            let signal = FaceSignal.tracked(frame.timestamp, pucker: pucker, headYaw: yaw)
            lastFaceWallTime = Date().timeIntervalSince1970
            DispatchQueue.main.async { [weak self] in
                self?.onSignal?(signal)
            }
        }
    }

    func session(_ session: ARSession, didFailWithError error: Error) {
        let signal = FaceSignal.unavailable(Date().timeIntervalSince1970)
        DispatchQueue.main.async { [weak self] in
            self?.onSignal?(signal)
        }
    }

    func session(_ session: ARSession, wasInterrupted sessionWasInterrupted: Bool) {
        guard sessionWasInterrupted else { return }
        let signal = FaceSignal.unavailable(Date().timeIntervalSince1970)
        DispatchQueue.main.async { [weak self] in
            self?.onSignal?(signal)
        }
    }
}
