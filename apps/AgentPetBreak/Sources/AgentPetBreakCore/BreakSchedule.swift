import Foundation

public enum DueDecision: Equatable, Sendable {
    case none
    case showReminder
    case skippedLateReminder
}

public struct BreakSchedule: Equatable, Sendable {
    public var intervalMinutes: Int
    public var nextReminder: Date?
    public var quietUntil: Date?
    public var isPaused: Bool

    public init(
        intervalMinutes: Int = 40,
        nextReminder: Date? = nil,
        quietUntil: Date? = nil,
        isPaused: Bool = false
    ) {
        self.intervalMinutes = max(1, intervalMinutes)
        self.nextReminder = nextReminder
        self.quietUntil = quietUntil
        self.isPaused = isPaused
    }

    public mutating func startIfNeeded(now: Date) {
        guard nextReminder == nil else { return }
        nextReminder = now.addingTimeInterval(TimeInterval(intervalMinutes * 60))
    }

    @discardableResult
    public mutating func checkDue(
        now: Date,
        gracePeriod: TimeInterval = 5 * 60
    ) -> DueDecision {
        guard !isPaused else { return .none }

        if let quietUntil, quietUntil > now {
            return .none
        }
        if let quietUntil, quietUntil <= now {
            self.quietUntil = nil
        }

        startIfNeeded(now: now)
        guard let nextReminder, now >= nextReminder else {
            return .none
        }

        let lateness = now.timeIntervalSince(nextReminder)
        if lateness > gracePeriod {
            self.nextReminder = now.addingTimeInterval(TimeInterval(intervalMinutes * 60))
            return .skippedLateReminder
        }

        self.nextReminder = nil
        return .showReminder
    }

    public mutating func scheduleNextCycle(now: Date, breakMinutes: Int = 0) {
        let totalMinutes = max(0, breakMinutes) + intervalMinutes
        nextReminder = now.addingTimeInterval(TimeInterval(totalMinutes * 60))
    }

    public mutating func snooze(now: Date, minutes: Int = 5) {
        nextReminder = now.addingTimeInterval(TimeInterval(max(1, minutes) * 60))
    }

    public mutating func quietForToday(
        now: Date,
        calendar: Calendar = .current,
        resumeHour: Int = 8
    ) {
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) ?? now.addingTimeInterval(24 * 60 * 60)
        let startOfTomorrow = calendar.startOfDay(for: tomorrow)
        let resume = calendar.date(byAdding: .hour, value: resumeHour, to: startOfTomorrow) ?? startOfTomorrow
        quietUntil = resume
        nextReminder = resume.addingTimeInterval(TimeInterval(intervalMinutes * 60))
    }

    public mutating func setPaused(_ paused: Bool, now: Date) {
        isPaused = paused
        if !paused {
            nextReminder = now.addingTimeInterval(TimeInterval(intervalMinutes * 60))
        }
    }

    public mutating func changeInterval(minutes: Int, now: Date) {
        intervalMinutes = max(1, minutes)
        nextReminder = now.addingTimeInterval(TimeInterval(intervalMinutes * 60))
    }
}
