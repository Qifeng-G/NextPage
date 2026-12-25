import Foundation

public enum SensitivityPreset: String, CaseIterable {
    case low
    case medium
    case high

    public var puckerTrigger: Double {
        switch self {
        case .low: return 0.70
        case .medium: return 0.55
        case .high: return 0.45
        }
    }
}

/// UserDefaults-backed settings with injectable suite so tests run in isolation.
public final class SettingsStore {
    private let defaults: UserDefaults

    private enum Key {
        static let pucker = "nextpage.puckerThreshold"
        static let yaw = "nextpage.yawThreshold"
        static let headTurn = "nextpage.headTurnEnabled"
        static let gesture = "nextpage.gestureEnabled"
        static let lastDocument = "nextpage.lastDocumentID"
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var puckerThreshold: Double {
        get { readDouble(Key.pucker, default: 0.55, minValue: 0.30, maxValue: 0.90) }
        set { defaults.set(clamp(newValue, 0.30, 0.90), forKey: Key.pucker) }
    }

    public var yawThreshold: Double {
        get { readDouble(Key.yaw, default: 25, minValue: 15, maxValue: 45) }
        set { defaults.set(clamp(newValue, 15, 45), forKey: Key.yaw) }
    }

    public var headTurnEnabled: Bool {
        get { defaults.object(forKey: Key.headTurn) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.headTurn) }
    }

    public var gestureEnabled: Bool {
        get { defaults.object(forKey: Key.gesture) as? Bool ?? false }
        set { defaults.set(newValue, forKey: Key.gesture) }
    }

    public var lastDocumentID: String? {
        get { defaults.string(forKey: Key.lastDocument) }
        set { defaults.set(newValue, forKey: Key.lastDocument) }
    }

    public func applyPreset(_ preset: SensitivityPreset) {
        puckerThreshold = preset.puckerTrigger
    }

    public func resetToDefaults() {
        for key in [Key.pucker, Key.yaw, Key.headTurn, Key.gesture, Key.lastDocument] {
            defaults.removeObject(forKey: key)
        }
    }

    private func readDouble(_ key: String, default defaultValue: Double, minValue: Double, maxValue: Double) -> Double {
        guard let value = defaults.object(forKey: key) as? Double else { return defaultValue }
        return self.clamp(value, minValue, maxValue)
    }

    private func clamp(_ value: Double, _ min: Double, _ max: Double) -> Double {
        Swift.min(Swift.max(value, min), max)
    }
}
