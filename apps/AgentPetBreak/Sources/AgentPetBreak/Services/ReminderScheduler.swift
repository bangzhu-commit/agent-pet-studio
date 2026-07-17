import AppKit
import Foundation

#if canImport(AgentPetBreakCore)
import AgentPetBreakCore
#endif

enum ReminderAction {
    case takeFiveMinuteBreak
    case snoozeFiveMinutes
    case quietForToday
    case dismissed
}

@MainActor
final class ReminderScheduler: NSObject {
    var onReminder: (() -> Void)?

    private enum DefaultsKey {
        static let intervalMinutes = "intervalMinutes"
        static let nextReminder = "nextReminder"
        static let quietUntil = "quietUntil"
        static let isPaused = "isPaused"
    }

    private let defaults: UserDefaults
    private(set) var schedule: BreakSchedule
    private var timer: Timer?
    private(set) var isPresenting = false

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        let savedInterval = defaults.integer(forKey: DefaultsKey.intervalMinutes)
        let interval = savedInterval > 0 ? savedInterval : 40
        let nextTimestamp = defaults.double(forKey: DefaultsKey.nextReminder)
        let quietTimestamp = defaults.double(forKey: DefaultsKey.quietUntil)

        schedule = BreakSchedule(
            intervalMinutes: interval,
            nextReminder: nextTimestamp > 0 ? Date(timeIntervalSince1970: nextTimestamp) : nil,
            quietUntil: quietTimestamp > 0 ? Date(timeIntervalSince1970: quietTimestamp) : nil,
            isPaused: defaults.bool(forKey: DefaultsKey.isPaused)
        )
        super.init()
    }

    func start(now: Date = Date()) {
        schedule.startIfNeeded(now: now)
        persist()
        timer?.invalidate()
        timer = Timer.scheduledTimer(
            timeInterval: 1,
            target: self,
            selector: #selector(tick),
            userInfo: nil,
            repeats: true
        )
        RunLoop.main.add(timer!, forMode: .common)
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    @objc
    private func tick() {
        guard !isPresenting else { return }

        switch schedule.checkDue(now: Date()) {
        case .none:
            return
        case .skippedLateReminder:
            persist()
        case .showReminder:
            isPresenting = true
            persist()
            onReminder?()
        }
    }

    func handle(_ action: ReminderAction, now: Date = Date()) {
        isPresenting = false
        switch action {
        case .takeFiveMinuteBreak:
            schedule.scheduleNextCycle(now: now, breakMinutes: 5)
        case .snoozeFiveMinutes:
            schedule.snooze(now: now, minutes: 5)
        case .quietForToday:
            schedule.quietForToday(now: now)
        case .dismissed:
            schedule.scheduleNextCycle(now: now)
        }
        persist()
    }

    func showDemo() {
        guard !isPresenting else { return }
        isPresenting = true
        onReminder?()
    }

    func togglePause(now: Date = Date()) {
        schedule.setPaused(!schedule.isPaused, now: now)
        persist()
    }

    func setInterval(minutes: Int, now: Date = Date()) {
        schedule.changeInterval(minutes: minutes, now: now)
        persist()
    }

    func quietForToday(now: Date = Date()) {
        schedule.quietForToday(now: now)
        persist()
    }

    var nextReminderSummary: String {
        if schedule.isPaused {
            return "提醒已暂停"
        }
        if let quietUntil = schedule.quietUntil, quietUntil > Date() {
            return "安静到明天早上"
        }
        guard let nextReminder = schedule.nextReminder else {
            return isPresenting ? "腊月弟弟正在捣乱" : "等待下一轮"
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "HH:mm"
        return "下次提醒 \(formatter.string(from: nextReminder))"
    }

    private func persist() {
        defaults.set(schedule.intervalMinutes, forKey: DefaultsKey.intervalMinutes)
        defaults.set(schedule.nextReminder?.timeIntervalSince1970 ?? 0, forKey: DefaultsKey.nextReminder)
        defaults.set(schedule.quietUntil?.timeIntervalSince1970 ?? 0, forKey: DefaultsKey.quietUntil)
        defaults.set(schedule.isPaused, forKey: DefaultsKey.isPaused)
    }
}
