import AppKit

@MainActor
final class StatusMenuController: NSObject, NSMenuDelegate {
    private let scheduler: ReminderScheduler
    private let reminderController: ReminderWindowController
    private let statusItem: NSStatusItem
    private let titleItem = NSMenuItem()
    private let nextItem = NSMenuItem()
    private let pauseItem = NSMenuItem()
    private var intervalItems: [NSMenuItem] = []

    init(
        scheduler: ReminderScheduler,
        reminderController: ReminderWindowController
    ) {
        self.scheduler = scheduler
        self.reminderController = reminderController
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        super.init()
        configureStatusItem()
    }

    private func configureStatusItem() {
        if let button = statusItem.button {
            button.image = NSImage(
                systemSymbolName: "pawprint.fill",
                accessibilityDescription: "腊月弟弟休息提醒"
            )
            button.toolTip = "腊月弟弟休息提醒"
        }

        let menu = NSMenu()
        menu.delegate = self

        titleItem.title = "腊月弟弟 · 40分钟提醒"
        titleItem.isEnabled = false
        menu.addItem(titleItem)

        nextItem.isEnabled = false
        menu.addItem(nextItem)
        menu.addItem(.separator())

        menu.addItem(
            withTitle: "现在演示一次",
            action: #selector(showDemo),
            keyEquivalent: "d"
        ).target = self

        pauseItem.action = #selector(togglePause)
        pauseItem.target = self
        menu.addItem(pauseItem)

        let intervalParent = NSMenuItem(title: "提醒间隔", action: nil, keyEquivalent: "")
        let intervalMenu = NSMenu()
        for minutes in [20, 40, 60] {
            let item = NSMenuItem(
                title: "\(minutes) 分钟",
                action: #selector(changeInterval(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = minutes
            intervalMenu.addItem(item)
            intervalItems.append(item)
        }
        intervalParent.submenu = intervalMenu
        menu.addItem(intervalParent)

        let quietItem = menu.addItem(
            withTitle: "今天先别闹",
            action: #selector(quietForToday),
            keyEquivalent: ""
        )
        quietItem.target = self

        let hideItem = menu.addItem(
            withTitle: "立即隐藏",
            action: #selector(hideReminder),
            keyEquivalent: "\u{1b}"
        )
        hideItem.target = self

        menu.addItem(.separator())
        let quitItem = menu.addItem(
            withTitle: "退出",
            action: #selector(quit),
            keyEquivalent: "q"
        )
        quitItem.target = self

        statusItem.menu = menu
        refreshMenu()
    }

    func menuWillOpen(_ menu: NSMenu) {
        refreshMenu()
    }

    private func refreshMenu() {
        titleItem.title = "腊月弟弟 · \(scheduler.schedule.intervalMinutes)分钟提醒"
        nextItem.title = scheduler.nextReminderSummary
        pauseItem.title = scheduler.schedule.isPaused ? "继续提醒" : "暂停提醒"
        for item in intervalItems {
            let value = item.representedObject as? Int
            item.state = value == scheduler.schedule.intervalMinutes ? .on : .off
        }
    }

    @objc
    private func showDemo() {
        scheduler.showDemo()
    }

    @objc
    private func togglePause() {
        scheduler.togglePause()
        refreshMenu()
    }

    @objc
    private func changeInterval(_ sender: NSMenuItem) {
        guard let minutes = sender.representedObject as? Int else { return }
        scheduler.setInterval(minutes: minutes)
        refreshMenu()
    }

    @objc
    private func quietForToday() {
        reminderController.hideReminder(reportDismissal: false)
        scheduler.quietForToday()
        refreshMenu()
    }

    @objc
    private func hideReminder() {
        reminderController.hideReminder(reportDismissal: true)
    }

    @objc
    private func quit() {
        NSApplication.shared.terminate(nil)
    }
}
