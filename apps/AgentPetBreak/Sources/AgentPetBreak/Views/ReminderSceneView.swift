import AppKit

#if canImport(AgentPetBreakCore)
import AgentPetBreakCore
#endif

@MainActor
protocol ReminderSceneViewDelegate: AnyObject {
    func reminderScene(_ scene: ReminderSceneView, didChoose action: ReminderAction)
}

final class ReminderSceneView: NSView, ReminderBubbleViewDelegate {
    weak var delegate: ReminderSceneViewDelegate?

    private let spriteView: SpriteSheetView
    private let bubbleView = ReminderBubbleView(frame: NSRect(x: 188, y: 18, width: 520, height: 170))

    init(frame frameRect: NSRect, sheet: NSImage) {
        spriteView = SpriteSheetView(
            frame: NSRect(x: frameRect.width, y: 92, width: 180, height: 195),
            sheet: sheet
        )
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor

        addSubview(spriteView)
        bubbleView.delegate = self
        bubbleView.isHidden = true
        bubbleView.alphaValue = 0
        addSubview(bubbleView)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override var isFlipped: Bool {
        true
    }

    func reset() {
        bubbleView.isHidden = true
        bubbleView.alphaValue = 0
        spriteView.frame.origin = NSPoint(x: bounds.width, y: 92)
        spriteView.update(state: .runningLeft, elapsed: 0)
    }

    func update(elapsed: TimeInterval) -> Bool {
        let spriteSize = spriteView.frame.size
        let isInteractive: Bool

        switch elapsed {
        case ..<3.0:
            let progress = smooth(elapsed / 3)
            spriteView.frame.origin = NSPoint(
                x: bounds.width - progress * (bounds.width - 44),
                y: 92 + sin(elapsed * 18) * 4
            )
            spriteView.update(state: .runningLeft, elapsed: elapsed)
            hideBubble()
            isInteractive = false

        case ..<5.4:
            let progress = smooth((elapsed - 3) / 2.4)
            spriteView.frame.origin = NSPoint(
                x: 44 + progress * 64,
                y: 92 - sin(progress * .pi) * 88
            )
            spriteView.update(state: .jumping, elapsed: elapsed)
            hideBubble()
            isInteractive = false

        case ..<7.3:
            spriteView.frame.origin = NSPoint(x: 108, y: 88)
            spriteView.update(state: .waving, elapsed: elapsed)
            hideBubble()
            isInteractive = false

        case ..<14.5:
            spriteView.frame.origin = NSPoint(x: 14, y: 88)
            spriteView.update(state: .waiting, elapsed: elapsed)
            showBubble(progress: min(1, (elapsed - 7.3) / 0.35))
            isInteractive = true

        default:
            let progress = smooth(min(1, (elapsed - 14.5) / 3))
            spriteView.frame.origin = NSPoint(
                x: 100 + progress * (bounds.width + spriteSize.width),
                y: 92 + sin(elapsed * 18) * 4
            )
            spriteView.update(state: .runningRight, elapsed: elapsed)
            hideBubble()
            isInteractive = false
        }

        return isInteractive
    }

    private func showBubble(progress: Double) {
        bubbleView.isHidden = false
        bubbleView.alphaValue = CGFloat(progress)
        bubbleView.frame.origin.y = 18 + CGFloat((1 - smooth(progress)) * 14)
    }

    private func hideBubble() {
        bubbleView.isHidden = true
        bubbleView.alphaValue = 0
    }

    private func smooth(_ value: Double) -> Double {
        let value = max(0, min(1, value))
        return value * value * (3 - 2 * value)
    }

    func reminderBubble(_ bubble: ReminderBubbleView, didChoose action: ReminderAction) {
        delegate?.reminderScene(self, didChoose: action)
    }
}
