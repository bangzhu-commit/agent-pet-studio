import Foundation

public enum SpriteState: String, CaseIterable, Sendable {
    case idle
    case runningRight
    case runningLeft
    case waving
    case jumping
    case failed
    case waiting
    case running
    case review
}

public struct SpriteAnimationSpec: Equatable, Sendable {
    public let row: Int
    public let frameDurations: [TimeInterval]

    public var frameCount: Int {
        frameDurations.count
    }

    public var cycleDuration: TimeInterval {
        frameDurations.reduce(0, +)
    }

    public init(row: Int, frameDurations: [TimeInterval]) {
        self.row = row
        self.frameDurations = frameDurations
    }

    public func frameIndex(at elapsed: TimeInterval) -> Int {
        guard !frameDurations.isEmpty else { return 0 }
        let duration = max(cycleDuration, 0.001)
        var position = elapsed.truncatingRemainder(dividingBy: duration)
        if position < 0 {
            position += duration
        }

        for (index, frameDuration) in frameDurations.enumerated() {
            if position < frameDuration {
                return index
            }
            position -= frameDuration
        }
        return frameDurations.count - 1
    }

    public static func spec(for state: SpriteState) -> SpriteAnimationSpec {
        switch state {
        case .idle:
            return .init(row: 0, frameDurations: milliseconds(280, 110, 110, 140, 140, 320))
        case .runningRight:
            return .init(row: 1, frameDurations: milliseconds(120, 120, 120, 120, 120, 120, 120, 220))
        case .runningLeft:
            return .init(row: 2, frameDurations: milliseconds(120, 120, 120, 120, 120, 120, 120, 220))
        case .waving:
            return .init(row: 3, frameDurations: milliseconds(140, 140, 140, 280))
        case .jumping:
            return .init(row: 4, frameDurations: milliseconds(140, 140, 140, 140, 280))
        case .failed:
            return .init(row: 5, frameDurations: milliseconds(140, 140, 140, 140, 140, 140, 140, 240))
        case .waiting:
            return .init(row: 6, frameDurations: milliseconds(150, 150, 150, 150, 150, 260))
        case .running:
            return .init(row: 7, frameDurations: milliseconds(120, 120, 120, 120, 120, 220))
        case .review:
            return .init(row: 8, frameDurations: milliseconds(150, 150, 150, 150, 150, 280))
        }
    }

    private static func milliseconds(_ values: Int...) -> [TimeInterval] {
        values.map { TimeInterval($0) / 1_000 }
    }
}
