import Foundation
import Combine

/// Orchestrates face signals → gesture detection → page turns, backed by an injectable
/// library, settings store and face-signal source (the main test seam).
public final class ViewerModel: ObservableObject {
    public let library: DocumentLibrary
    public let settings: SettingsStore
    public let source: FaceSignalSource
    public private(set) var detector: FaceGestureDetector

    @Published public private(set) var currentDocument: DocumentInfo?
    @Published public private(set) var pageIndex: Int = 0
    @Published public private(set) var pageCount: Int = 0
    @Published public private(set) var trackingStatus: TrackingStatus = .off
    @Published public var gestureEnabled: Bool
    @Published public var headTurnEnabled: Bool
    @Published public var puckerThreshold: Double
    @Published public var yawThreshold: Double
    @Published public var toast: String?
    @Published public private(set) var lastPucker: Double = 0
    @Published public private(set) var lastYaw: Double = 0

    public init(library: DocumentLibrary,
                settings: SettingsStore,
                source: FaceSignalSource,
                detector: FaceGestureDetector = FaceGestureDetector()) {
        self.library = library
        self.settings = settings
        self.source = source
        self.detector = detector

        gestureEnabled = settings.gestureEnabled
        headTurnEnabled = settings.headTurnEnabled
        puckerThreshold = settings.puckerThreshold
        yawThreshold = settings.yawThreshold

        self.detector.updateParameters(currentParameters())
        source.onSignal = { [weak self] signal in
            self?.handleSignal(signal)
        }
    }

    private func currentParameters() -> GestureParameters {
        var parameters = GestureParameters.default
        parameters.puckerTrigger = puckerThreshold
        parameters.yawTrigger = yawThreshold
        parameters.headTurnEnabled = headTurnEnabled
        return parameters
    }

    public func open(_ document: DocumentInfo) {
        currentDocument = document
        pageCount = library.pageCount(for: document)
        pageIndex = min(max(document.lastPageIndex, 0), max(pageCount - 1, 0))
        library.recordOpen(id: document.id)
        detector.reset()
        if gestureEnabled {
            trackingStatus = .searching
            source.start()
        }
    }

    public func close() {
        persistPage()
        currentDocument = nil
        source.stop()
        trackingStatus = .off
    }

    public func nextPage() { turn(+1) }
    public func previousPage() { turn(-1) }

    private func turn(_ delta: Int) {
        guard currentDocument != nil, pageCount > 0 else { return }
        if delta > 0, pageIndex >= pageCount - 1 {
            toast = "已是最后一页"
            return
        }
        if delta < 0, pageIndex <= 0 {
            toast = "已是第一页"
            return
        }
        pageIndex = min(max(pageIndex + delta, 0), pageCount - 1)
        persistPage()
    }

    public func jump(toPage page: Int) {
        guard pageCount > 0 else { return }
        pageIndex = min(max(page, 0), pageCount - 1)
        persistPage()
    }

    public func setGestureEnabled(_ enabled: Bool) {
        gestureEnabled = enabled
        settings.gestureEnabled = enabled
        if enabled {
            detector.reset()
            trackingStatus = .searching
            source.start()
        } else {
            source.stop()
            detector.reset()
            trackingStatus = .off
        }
    }

    public func setHeadTurnEnabled(_ enabled: Bool) {
        headTurnEnabled = enabled
        settings.headTurnEnabled = enabled
        detector.updateParameters(currentParameters())
    }

    public func setPuckerThreshold(_ value: Double) {
        puckerThreshold = min(max(value, 0.30), 0.90)
        settings.puckerThreshold = puckerThreshold
        detector.updateParameters(currentParameters())
    }

    public func setYawThreshold(_ value: Double) {
        yawThreshold = min(max(value, 15), 45)
        settings.yawThreshold = yawThreshold
        detector.updateParameters(currentParameters())
    }

    public func applyPreset(_ preset: SensitivityPreset) {
        setPuckerThreshold(preset.puckerTrigger)
    }

    public func handleSignal(_ signal: FaceSignal) {
        guard gestureEnabled else {
            detector.reset()
            return
        }
        switch signal.presence {
        case .tracked: trackingStatus = .tracking
        case .noFace: trackingStatus = .noFace
        case .unavailable: trackingStatus = .unsupported
        }
        if signal.presence == .tracked {
            lastPucker = signal.pucker ?? 0
            lastYaw = signal.headYaw ?? 0
        }
        guard let intent = detector.process(signal) else { return }
        switch intent {
        case .nextPage: nextPage()
        case .previousPage: previousPage()
        }
    }

    private func persistPage() {
        guard let document = currentDocument else { return }
        library.recordPage(id: document.id, page: pageIndex)
    }
}
