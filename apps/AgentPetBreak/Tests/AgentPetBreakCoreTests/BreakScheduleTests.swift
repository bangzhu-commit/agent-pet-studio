import AgentPetBreakCore
import Foundation
import Testing

@Test
func startsWithFortyMinuteDefault() {
    let now = Date(timeIntervalSince1970: 1_000)
    var schedule = BreakSchedule()
    schedule.startIfNeeded(now: now)

    #expect(schedule.nextReminder == now.addingTimeInterval(40 * 60))
}

@Test
func dueReminderIsShownWithinGracePeriod() {
    let due = Date(timeIntervalSince1970: 10_000)
    var schedule = BreakSchedule(nextReminder: due)

    let decision = schedule.checkDue(now: due.addingTimeInterval(30))

    #expect(decision == .showReminder)
    #expect(schedule.nextReminder == nil)
}

@Test
func staleReminderIsSkippedAfterWake() {
    let due = Date(timeIntervalSince1970: 10_000)
    let now = due.addingTimeInterval(10 * 60)
    var schedule = BreakSchedule(nextReminder: due)

    let decision = schedule.checkDue(now: now)

    #expect(decision == .skippedLateReminder)
    #expect(schedule.nextReminder == now.addingTimeInterval(40 * 60))
}

@Test
func fiveMinuteBreakStartsNextCycleAfterFortyFiveMinutes() {
    let now = Date(timeIntervalSince1970: 10_000)
    var schedule = BreakSchedule(intervalMinutes: 40)

    schedule.scheduleNextCycle(now: now, breakMinutes: 5)

    #expect(schedule.nextReminder == now.addingTimeInterval(45 * 60))
}

@Test
func changingIntervalResetsCountdown() {
    let now = Date(timeIntervalSince1970: 10_000)
    var schedule = BreakSchedule(intervalMinutes: 40)

    schedule.changeInterval(minutes: 20, now: now)

    #expect(schedule.intervalMinutes == 20)
    #expect(schedule.nextReminder == now.addingTimeInterval(20 * 60))
}
