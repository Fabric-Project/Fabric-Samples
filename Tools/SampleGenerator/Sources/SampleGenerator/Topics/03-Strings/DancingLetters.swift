import Fabric
import simd

/// Text split into letters, each with a transform of its own.
@MainActor
enum DancingLetters: SampleLesson
{
    static let fileName = "05 - Dancing Letters.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let letters = sample.add(ExtrudedTextGeometryNode(context: context), column: 0, row: 0, named: "Words in Pieces")
        sample.set(letters, "inputText", to: "Let's dance")
        sample.set(letters, "inputFont", to: "Arial Rounded MT Bold")
        sample.set(letters, "inputPieceGeneration", to: "Character")
        let pieces = sample.add(PieceInfoNode(context: context), column: 1, row: 1, named: "Where Each Letter Is")
        let clock = sample.addClock(rate: 1.0, column: 0, row: 1, named: "Tempo")
        let height = sample.add(PassThroughNode<Float>(context: context), column: 0, row: 2, named: "Jump Height")
        sample.set(height, "input", to: Float(0.45))
        let delay = sample.add(PassThroughNode<Float>(context: context), column: 0, row: 3, named: "Delay Between Letters")
        sample.set(delay, "input", to: Float(0.45))

        let moves = sample.addMathExpression("""
        in middles: vec3[]; in time: float; in height: float; in delay: float;
        out moves = [ translate(middle + vec3(0, height * abs(sin(time * 3 - i * delay)), 0)) * rotateZ(0.3 * sin(time * 3 - i * delay)) * translate(middle * -1) for (i, middle) in middles ]
        """, column: 2, row: 1, named: "One Move per Letter")
        let posed = sample.add(TransformPiecesNode(context: context), column: 3, row: 0, named: "Move the Letters")
        let look = sample.addPhysicalMaterial(SampleColors.pink, roughness: 0.35, column: 3, row: 1, named: "Letter Look")
        let mesh = sample.addMesh(posed, look, column: 4, row: 0, named: "Letters", at: simd_float3(0.0, -0.15, 0.0))
        sample.set(mesh, "inputScale", to: simd_float3(0.5, 0.5, 0.15))

        let light = sample.add(DirectionalLightNode(context: context), column: 4, row: 1, named: "Light")
        sample.set(light, "inputPosition", to: simd_float3(2.0, 3.0, 5.0))
        sample.set(light, "inputIntensity", to: Float(3.0))
        sample.set(light, "inputShadowStrength", to: Float(0.0))

        sample.connect(letters, "outputGeometry", to: pieces, "inputGeometry")
        sample.connect(letters, "outputGeometry", to: posed, "inputGeometry")
        sample.connect(pieces, "outputCenters", to: moves, "middles")
        sample.connect(clock, "outputNumber", to: moves, "time")
        sample.connect(height, "output", to: moves, "height")
        sample.connect(delay, "output", to: moves, "delay")
        sample.connect(moves, "moves", to: posed, "inputTransforms")

        sample.publishControl(letters, "inputText", as: "Words")
        sample.publishControl(clock, "inputNumber", as: "Tempo")
        sample.publishControl(height, "input", as: "Jump Height")
        sample.publishControl(delay, "input", as: "Delay Between Letters")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Dancing Letters

    A word is usually one shape. Set *Pieces* to **Character** on a text node, and it remembers where each letter begins and ends.

    ### Moving one letter at a time

    1. **Where Each Letter Is** (*Piece Info*) lists the middle of every letter.
    2. **One Move per Letter** makes a list of **transforms**, one for each.
    3. **Move the Letters** (*Transform Pieces*) hands them out, first to first, second to second.

    ### Reading the formula

    Each letter's move has three parts. They work from right to left:

    1. `translate(middle * -1)`: bring the letter to the center of the world.
    2. `rotateZ(…)`: tilt it there.
    3. `translate(middle + …)`: put it back, a little higher.

    Why the trip to the center? Turning always happens around (0, 0, 0). Skip it, and the letters would swing round the middle of the *word*, not their own.

    ### The wave

    `i` is the letter's number. Taking `i * delay` off the time makes each letter do what the one before it did, a moment later.
    """

    static let tryThis = """
    ### Try this

    1. Set **Delay Between Letters** to **0**: everyone jumps together. Set it to **1.57**: neighbours take turns.
    2. Set *Pieces* to **Word** on **Words in Pieces**.
    3. In the formula, change `rotateZ` to `rotateY`.
    4. Add `* scale(1 + 0.5 * sin(time * 3 - i * delay))` just after the `rotateZ(…)` part.
    """
}
