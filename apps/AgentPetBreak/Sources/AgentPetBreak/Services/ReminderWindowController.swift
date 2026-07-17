import AppKit

@MainActor
final class ReminderWindowController: NSObject, ReminderSceneViewDelegate {
    var onAction: ((ReminderAction) -> Void)?

    private let panelSize = NSSize(width: 720, height: 300)
    private let panel: PetPanel
    private let sceneView: ReminderSceneView
    private var animationTimer: Timer?
    private var startedAt: TimeInterval = 0
    private var hasReportedAction = false

    override init() {
        guard
            let spriteURL = SpriteResourceLocator.find(),
            let spriteSheet = NSImage(contentsOf: spriteURL)
        else {
            fatalError("Missing bundled spritesheet.webp")
        }

        panel = PetPanel(
            contentRect: NSRect(origin: .zero, size: panelSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        sceneView = ReminderSceneView(
            frame: NSRect(origin: .zero, size: panelSize),
            sheet: spriteSheet
        )
        super.init()

        sceneView.delegate = self
        configurePanel()
    }

    private func configurePanel() {
        panel.contentView = sceneView
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .floating
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.becomesKeyOnlyIfNeeded = true
        panel.isMovable = false
        panel.isReleasedWhenClosed = false
        panel.collectionBehavior = [.canJoinAllSpaces, .transient, .ignoresCycle]
        panel.ignoresMouseEvents = true
        panel.title = "腊月弟弟休息提醒"
        panel.setAccessibilityLabel("腊月弟弟休息提醒")
    }

    func showReminder() {
        animationTimer?.invalidate()
        hasReportedAction = false
        sceneView.reset()
        panel.ignoresMouseEvents = true
        placeOnCurrentScreen()
        panel.orderFrontRegardless()

        startedAt = ProcessInfo.processInfo.systemUptime
        animationTimer = Timer.scheduledTimer(
            timeInterval: 1.0 / 30.0,
            target: self,
            selector: #selector(updateAnimation),
            userInfo: nil,
            repeats: true
        )
        RunLoop.main.add(animationTimer!, forMode: .common)
    }

    func hideReminder(reportDismissal: Bool) {
        let wasVisible = panel.isVisible
        stopAnimation()
        panel.orderOut(nil)
        if reportDismissal, wasVisible {
            report(.dismissed)
        }
    }

    @objc
    private func updateAnimation() {
        let elapsed = ProcessInfo.processInfo.systemUptime - startedAt
        let interactive = sceneView.update(elapsed: elapsed)
        panel.ignoresMouseEvents = !interactive

        if elapsed >= 17.5 {
            stopAnimation()
            panel.orderOut(nil)
            report(.dismissed)
        }
    }

    private func placeOnCurrentScreen() {
        let mouseLocation = NSEvent.mouseLocation
        let screen = NSScreen.screens.first {
            NSMouseInRect(mouseLocation, $0.frame, false)
        } ?? NSScreen.main ?? NSScreen.screens[0]

        let visible = screen.visibleFrame
        let width = min(panelSize.width, max(480, visible.width - 24))
        let origin = NSPoint(
            x: visible.midX - width / 2,
            y: visible.minY + 22
        )
        panel.setFrame(NSRect(origin: origin, size: NSSize(width: width, height: panelSize.height)), display: true)
        sceneView.frame = NSRect(origin: .zero, size: NSSize(width: width, height: panelSize.height))
    }

    private func stopAnimation() {
        animationTimer?.invalidate()
        animationTimer = nil
        panel.ignoresMouseEvents = true
    }

    private func report(_ action: ReminderAction) {
        guard !hasReportedAction else { return }
        hasReportedAction = true
        onAction?(action)
    }

    func reminderScene(_ scene: ReminderSceneView, didChoose action: ReminderAction) {
        stopAnimation()
        panel.orderOut(nil)
        report(action)
    }
}

private enum SpriteResourceLocator {
    static func find() -> URL? {
        if let bundled = Bundle.main.url(forResource: "spritesheet", withExtension: "webp") {
            return bundled
        }

        if let resourceURL = Bundle.main.resourceURL {
            let direct = resourceURL.appendingPathComponent("spritesheet.webp")
            if FileManager.default.fileExists(atPath: direct.path) {
                return direct
            }
        }

        guard let executableURL = Bundle.main.executableURL else {
            return nil
        }
        let executableDirectory = executableURL.deletingLastPathComponent()
        let directCandidates = [
            executableDirectory.appendingPathComponent("spritesheet.webp"),
            executableDirectory
                .deletingLastPathComponent()
                .appendingPathComponent("Resources/spritesheet.webp")
        ]
        if let match = directCandidates.first(where: {
            FileManager.default.fileExists(atPath: $0.path)
        }) {
            return match
        }

        let siblings = (try? FileManager.default.contentsOfDirectory(
            at: executableDirectory,
            includingPropertiesForKeys: nil
        )) ?? []
        for bundleURL in siblings where bundleURL.pathExtension == "bundle" {
            let candidate = bundleURL.appendingPathComponent("spritesheet.webp")
            if FileManager.default.fileExists(atPath: candidate.path) {
                return candidate
            }
        }
        return nil
    }
}
