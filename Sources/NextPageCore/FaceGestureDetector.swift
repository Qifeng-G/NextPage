import Foundation

public struct GestureParameters: Equatable {
    public var puckerTrigger: Double
    public var puckerRelease: Double
    public var puckerHold: TimeInterval
    public var yawTrigger: Double
    public var yawRelease: Double
    public var yawHold: TimeInterval
    public var cooldown: TimeInterval
    public var gap: TimeInterval
    public var headTurnEnabled: Bool

    public init(puckerTrigger: Double = 0.55,
                puckerRelease: Double = 0.25,
                puckerHold: TimeInterval = 0.12,
                yawTrigger: Double = 25,
                yawRelease: Double = 10,
                yawHold: TimeInterval = 0.15,
                cooldown: TimeInterval = 1.0,
                gap: TimeInterval = 0.5,
                headTurnEnabled: Bool = true) {
        self.puckerTrigger = puckerTrigger
        self.puckerRelease = puckerRelease
        self.puckerHold = puckerHold
        self.yawTrigger = yawTrigger
        self.yawRelease = yawRelease
        self.yawHold = yawHold
        self.cooldown = cooldown
        self.gap = gap
        self.headTurnEnabled = headTurnEnabled
    }

    public static let `default` = GestureParameters()

    public func clamped() -> GestureParameters {
        var copy = self
        copy.puckerTrigger = min(max(copy.puckerTrigger, 0.30), 0.90)
        copy.yawTrigger = min(max(copy.yawTrigger, 15), 45)
        return copy
    }
}

enum ChannelState: Equatable {
    case idle
    case holding(start: TimeInterval)
    case cooldown(trigger: TimeInterval, released: Bool)
}

/// Pure, timestamp-driven state machine turning face signals into page-turn intents.
/// Two gesture channels (pucker → next; head yaw left → previous, right → next) share a
/// post-trigger cooldown so a single sustained action never turns more than one page.
public struct FaceGestureDetector {
    public private(set) var parameters: GestureParameters

    private var puckerState = ChannelState.idle
    private var leftState = ChannelState.idle
    private var rightState = ChannelState.idle
    private var lastTimestamp: TimeInterval?
    private var globalCooldownUntil: TimeInterval = 0

    public init(parameters: GestureParameters = .default) {
        self.parameters = parameters.clamped()
    }

    public mutating func reset() {
        puckerState = .idle
        leftState = .idle
        rightState = .idle
        lastTimestamp = nil
        globalCooldownUntil = 0
    }

    public mutating func updateParameters(_ newParameters: GestureParameters) {
        parameters = newParameters.clamped()
        reset()
    }

    public mutating func process(_ signal: FaceSignal) -> GestureIntent? {
        guard signal.presence == .tracked,
              let pucker = signal.pucker,
              let yaw = signal.headYaw else {
            reset()
            return nil
        }

        let t = signal.timestamp
        if let last = lastTimestamp, t - last > parameters.gap {
            reset()
        }
        lastTimestamp = t

        if let intent = Self.advance(&puckerState,
                                     score: pucker,
                                     trigger: parameters.puckerTrigger,
                                     release: parameters.puckerRelease,
                                     hold: parameters.puckerHold,
                                     cooldown: parameters.cooldown,
                                     t: t,
                                     intent: .nextPage,
                                     globalCooldown: &globalCooldownUntil) {
            return intent
        }

        if parameters.headTurnEnabled {
            if let intent = Self.advance(&leftState,
                                         score: -yaw,
                                         trigger: parameters.yawTrigger,
                                         release: parameters.yawRelease,
                                         hold: parameters.yawHold,
                                         cooldown: parameters.cooldown,
                                         t: t,
                                         intent: .previousPage,
                                         globalCooldown: &globalCooldownUntil) {
                return intent
            }
            if let intent = Self.advance(&rightState,
                                         score: yaw,
                                         trigger: parameters.yawTrigger,
                                         release: parameters.yawRelease,
                                         hold: parameters.yawHold,
                                         cooldown: parameters.cooldown,
                                         t: t,
                                         intent: .nextPage,
                                         globalCooldown: &globalCooldownUntil) {
                return intent
            }
        } else {
            leftState = .idle
            rightState = .idle
        }

        return nil
    }

    private static func advance(_ state: inout ChannelState,
                                score: Double,
                                trigger: Double,
                                release: Double,
                                hold: TimeInterval,
                                cooldown: TimeInterval,
                                t: TimeInterval,
                                intent: GestureIntent,
                                globalCooldown: inout TimeInterval) -> GestureIntent? {
        switch state {
        case .idle:
            if score >= trigger {
                state = .holding(start: t)
            }
        case .holding(let start):
            if score < trigger {
                state = .idle
            } else if t - start >= hold {
                state = .cooldown(trigger: t, released: false)
                if t >= globalCooldown {
                    globalCooldown = t + cooldown
                    return intent
                }
            }
        case .cooldown(let triggerTime, let released):
            var didRelease = released
            if score <= release { didRelease = true }
            if didRelease && t - triggerTime >= cooldown {
                state = .idle
            } else {
                state = .cooldown(trigger: triggerTime, released: didRelease)
            }
        }
        return nil
    }
}
