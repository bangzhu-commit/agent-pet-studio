import AgentPetBreakCore
import Testing

@Test
func runningAnimationUsesEightFrames() {
    let spec = SpriteAnimationSpec.spec(for: .runningLeft)

    #expect(spec.row == 2)
    #expect(spec.frameCount == 8)
}

@Test
func frameIndexWrapsAtCycleBoundary() {
    let spec = SpriteAnimationSpec(row: 1, frameDurations: [0.1, 0.2, 0.3])

    #expect(spec.frameIndex(at: 0.0) == 0)
    #expect(spec.frameIndex(at: 0.1) == 1)
    #expect(spec.frameIndex(at: 0.31) == 2)
    #expect(spec.frameIndex(at: 0.6) == 0)
}
