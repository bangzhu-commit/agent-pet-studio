import AppKit

#if canImport(AgentPetBreakCore)
import AgentPetBreakCore
#endif

final class SpriteSheetView: NSView {
    private let cellSize = CGSize(width: 192, height: 208)
    private let sheet: NSImage
    private var state: SpriteState = .idle
    private var elapsed: TimeInterval = 0

    init(frame frameRect: NSRect, sheet: NSImage) {
        self.sheet = sheet
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.masksToBounds = false
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override var isOpaque: Bool {
        false
    }

    func update(state: SpriteState, elapsed: TimeInterval) {
        self.state = state
        self.elapsed = elapsed
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        let spec = SpriteAnimationSpec.spec(for: state)
        let column = spec.frameIndex(at: elapsed)
        let sourceY = sheet.size.height - CGFloat(spec.row + 1) * cellSize.height
        let sourceRect = NSRect(
            x: CGFloat(column) * cellSize.width,
            y: sourceY,
            width: cellSize.width,
            height: cellSize.height
        )

        NSGraphicsContext.current?.imageInterpolation = .high
        NSGraphicsContext.saveGraphicsState()
        let shadow = NSShadow()
        shadow.shadowColor = NSColor.black.withAlphaComponent(0.28)
        shadow.shadowBlurRadius = 10
        shadow.shadowOffset = NSSize(width: 5, height: -7)
        shadow.set()
        sheet.draw(
            in: bounds,
            from: sourceRect,
            operation: .sourceOver,
            fraction: 1,
            respectFlipped: true,
            hints: [.interpolation: NSImageInterpolation.high]
        )
        NSGraphicsContext.restoreGraphicsState()
    }
}
