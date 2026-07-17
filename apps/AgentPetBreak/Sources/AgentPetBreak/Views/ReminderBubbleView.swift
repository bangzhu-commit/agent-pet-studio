import AppKit

@MainActor
protocol ReminderBubbleViewDelegate: AnyObject {
    func reminderBubble(_ bubble: ReminderBubbleView, didChoose action: ReminderAction)
}

final class ReminderBubbleView: NSView {
    weak var delegate: ReminderBubbleViewDelegate?

    private let titleLabel = NSTextField(labelWithString: "你已经工作 40 分钟啦")
    private let messageLabel = NSTextField(labelWithString: "腊月弟弟决定来捣乱一下。起来走走？")

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor(calibratedRed: 0.98, green: 0.97, blue: 0.94, alpha: 0.98).cgColor
        layer?.cornerRadius = 20
        layer?.borderWidth = 1
        layer?.borderColor = NSColor(calibratedWhite: 0.75, alpha: 0.45).cgColor
        layer?.shadowColor = NSColor.black.cgColor
        layer?.shadowOpacity = 0.24
        layer?.shadowRadius = 18
        layer?.shadowOffset = CGSize(width: 0, height: -8)

        configureLabels()
        configureButtons()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override var isFlipped: Bool {
        true
    }

    private func configureLabels() {
        titleLabel.font = .systemFont(ofSize: 22, weight: .semibold)
        titleLabel.textColor = NSColor(calibratedWhite: 0.15, alpha: 1)
        titleLabel.frame = NSRect(x: 28, y: 22, width: 450, height: 30)
        addSubview(titleLabel)

        messageLabel.font = .systemFont(ofSize: 15)
        messageLabel.textColor = NSColor(calibratedWhite: 0.35, alpha: 1)
        messageLabel.frame = NSRect(x: 28, y: 60, width: 460, height: 24)
        addSubview(messageLabel)
    }

    private func configureButtons() {
        let rest = makeButton(
            title: "休息 5 分钟",
            frame: NSRect(x: 28, y: 108, width: 136, height: 40),
            fill: NSColor(calibratedRed: 0.18, green: 0.43, blue: 0.32, alpha: 1),
            textColor: .white,
            action: #selector(restFiveMinutes)
        )
        addSubview(rest)

        let snooze = makeButton(
            title: "稍后 5 分钟",
            frame: NSRect(x: 176, y: 108, width: 128, height: 40),
            fill: NSColor(calibratedWhite: 0.90, alpha: 1),
            textColor: NSColor(calibratedWhite: 0.25, alpha: 1),
            action: #selector(snoozeFiveMinutes)
        )
        addSubview(snooze)

        let quiet = makeButton(
            title: "今天先别闹",
            frame: NSRect(x: 316, y: 108, width: 142, height: 40),
            fill: NSColor(calibratedWhite: 0.90, alpha: 1),
            textColor: NSColor(calibratedWhite: 0.25, alpha: 1),
            action: #selector(quietForToday)
        )
        addSubview(quiet)

        let close = makeButton(
            title: "×",
            frame: NSRect(x: 472, y: 14, width: 32, height: 32),
            fill: .clear,
            textColor: NSColor(calibratedWhite: 0.35, alpha: 1),
            action: #selector(dismiss)
        )
        addSubview(close)
    }

    private func makeButton(
        title: String,
        frame: NSRect,
        fill: NSColor,
        textColor: NSColor,
        action: Selector
    ) -> NSButton {
        let button = NSButton(frame: frame)
        button.title = title
        button.target = self
        button.action = action
        button.isBordered = false
        button.wantsLayer = true
        button.layer?.backgroundColor = fill.cgColor
        button.layer?.cornerRadius = frame.height / 2
        button.attributedTitle = NSAttributedString(
            string: title,
            attributes: [
                .font: NSFont.systemFont(ofSize: 14, weight: .medium),
                .foregroundColor: textColor
            ]
        )
        return button
    }

    @objc
    private func restFiveMinutes() {
        delegate?.reminderBubble(self, didChoose: .takeFiveMinuteBreak)
    }

    @objc
    private func snoozeFiveMinutes() {
        delegate?.reminderBubble(self, didChoose: .snoozeFiveMinutes)
    }

    @objc
    private func quietForToday() {
        delegate?.reminderBubble(self, didChoose: .quietForToday)
    }

    @objc
    private func dismiss() {
        delegate?.reminderBubble(self, didChoose: .dismissed)
    }
}
