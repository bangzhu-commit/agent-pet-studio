import Foundation

@main
struct ManualCoreTests {
    static func main() {
        let now = Date(timeIntervalSince1970: 1_000)

        var defaultSchedule = BreakSchedule()
        defaultSchedule.startIfNeeded(now: now)
        precondition(defaultSchedule.nextReminder == now.addingTimeInterval(40 * 60))

        let due = Date(timeIntervalSince1970: 10_000)
        var dueSchedule = BreakSchedule(nextReminder: due)
        precondition(dueSchedule.checkDue(now: due.addingTimeInterval(30)) == .showReminder)
        precondition(dueSchedule.nextReminder == nil)

        var staleSchedule = BreakSchedule(nextReminder: due)
        let lateNow = due.addingTimeInterval(10 * 60)
        precondition(staleSchedule.checkDue(now: lateNow) == .skippedLateReminder)
        precondition(staleSchedule.nextReminder == lateNow.addingTimeInterval(40 * 60))

        let running = SpriteAnimationSpec.spec(for: .runningLeft)
        precondition(running.row == 2)
        precondition(running.frameCount == 8)
        precondition(running.frameIndex(at: running.cycleDuration) == 0)

        print("Manual core tests passed")
    }
}
