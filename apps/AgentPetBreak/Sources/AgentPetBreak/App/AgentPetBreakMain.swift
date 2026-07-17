import AppKit

@main
struct AgentPetBreakMain {
    @MainActor
    static func main() {
        let application = NSApplication.shared
        let delegate = AppDelegate()
        application.delegate = delegate
        application.setActivationPolicy(.accessory)
        application.run()
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var scheduler: ReminderScheduler?
    private var reminderController: ReminderWindowController?
    private var statusMenuController: StatusMenuController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let scheduler = ReminderScheduler()
        let reminderController = ReminderWindowController()
        let statusMenuController = StatusMenuController(
            scheduler: scheduler,
            reminderController: reminderController
        )

        scheduler.onReminder = { [weak reminderController] in
            reminderController?.showReminder()
        }
        reminderController.onAction = { [weak scheduler] action in
            scheduler?.handle(action)
        }

        self.scheduler = scheduler
        self.reminderController = reminderController
        self.statusMenuController = statusMenuController
        scheduler.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        scheduler?.stop()
    }
}
