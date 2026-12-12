import Fabric
import simd

/// A word whose surface keeps coming loose and blowing away.
@MainActor
enum WordsIntoDust: SampleLesson
{
    static let fileName = "13 - Particles, Words into Dust.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let step = ParticleParts.addStep(sample, column: 0, row: 3)
        let lifetime = ParticleParts.addNumber(sample, 2.0, column: 0, row: 4, named: "Lifetime")
        let perFrame = sample.add(PassThroughNode<Int>(context: context), column: 0, row: 0, named: "New per Frame")
        sample.set(perFrame, "input", to: 2_000)

        // Dust comes off the word's own surface
        let word = sample.add(ExtrudedTextGeometryNode(context: context), column: 1, row: 0, named: "Word")
        sample.set(word, "inputText", to: "FABRIC")
        sample.set(word, "inputFont", to: "Arial Rounded MT Bold")
        let size = sample.addMathExpression("translate(vec3(-0.15, -0.1, 0)) * scale(vec3(size, size, 0.1))", column: 1, row: 1, named: "Size and Place")
        sample.set(size, "size", to: Float(0.62))
        let frame = sample.add(RenderInfoNode(context: context), column: 1, row: 3, named: "Frame Number")
        let surface = sample.add(PointsOnGeometryNode(context: context), column: 2, row: 0, named: "Points on the Word")
        sample.connect(word, "outputGeometry", to: surface, "inputGeometry")
        sample.connect(size, "result", to: surface, "inputTransform")
        sample.connect(perFrame, "output", to: surface, "inputCount")
        sample.connect(frame, "outputFrameNumber", to: surface, "inputSeed")

        let letGo = sample.add(StreamMathNode(context: context, sources: [:], initialStrategy: PortType.Vector3.rawValue), column: 3, row: 1, named: "Lift Off Gently")
        sample.set(letGo, "inputOperation", to: "Multiply")
        sample.set(letGo, "inputBValue", to: simd_float3(repeating: 0.05))
        sample.connect(surface, "outputNormals", to: letGo, "inputA")
        let births = ParticleParts.addBirths(sample, positions: sample.port(surface, "outputPositions"), velocities: sample.port(letGo, "outputStream"), perFrame: perFrame, column: 4, row: 0)

        // A steady wind, and gusts
        let wind = sample.addMathExpression("vec3(wind * step, wind * 0.35 * step, 0)", column: 4, row: 1, named: "Wind This Frame")
        sample.set(wind, "wind", to: Float(0.5))
        sample.connect(step, "output", to: wind, "step")
        let blown = sample.add(StreamMathNode(context: context, sources: [:], initialStrategy: PortType.Vector3.rawValue), column: 5, row: 0, named: "Speed + Wind")
        sample.connect(births, "outputStream.velocity.Vector 3", to: blown, "inputA")
        sample.connect(wind, "result", to: blown, "inputBValue")
        let gusts = sample.add(StreamNoiseNode(context: context), column: 5, row: 1, named: "Gusts")
        sample.set(gusts, "inputFrequency", to: Float(2.4))
        sample.set(gusts, "inputAmplitude", to: Float(0.5))
        let weather = sample.addClock(rate: 0.4, column: 4, row: 3, named: "Changing Weather")
        sample.connect(births, "outputStream.position.Vector 3", to: gusts, "inputPositions")
        sample.connect(weather, "outputNumber", to: gusts, "inputTime")

        let gusted = ParticleParts.addStepForward(sample, sample.port(blown, "outputStream"), by: sample.port(gusts, "outputNoise"), step: step, column: 6, row: 0, named: "… + Gusts")
        let moved = ParticleParts.addStepForward(sample, sample.port(births, "outputStream.position.Vector 3"), by: gusted, step: step, column: 7, row: 0, named: "Place + Speed")
        let alive = ParticleParts.addAgeAndLoop(sample, births: births, position: moved, velocity: gusted, step: step, lifetime: lifetime, column: 7, row: 0)
        let colors = ParticleParts.addAgingGlow(sample, of: alive, lifetime: lifetime, colors: ParticleParts.GlowColors(young: simd_float4(0.5, 0.32, 0.14, 1.0), old: simd_float4(0.08, 0.0, 0.14, 1.0)), pointSize: 3.0, column: 10, row: 0)

        sample.publishControl(word, "inputText", as: "Word")
        sample.publishControl(size, "size", as: "Letter Size")
        sample.publishControl(wind, "wind", as: "Wind")
        sample.publishControl(gusts, "inputAmplitude", as: "Gusts")
        sample.publishControl(lifetime, "input", as: "Lifetime (secs)")
        sample.publishControl(colors, "inputStartValue", as: "Young Color")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Particles: Words into Dust

    There's **no word** drawn here. All you see is dust. You can read it because the dust is always being born *on* the word, and only then blows away.

    ### Any shape can make particles

    **Points on the Word** (*Points on Geometry*) covers a Geometry's surface with random spots, spread evenly. It gives two things:

    - **Positions**: where each spot is.
    - **Normals**: which way the surface faces there.

    New dust starts at a position, and leaves along its normal: straight off the surface, like steam.

    Text, models, rings: if it's a Geometry, it can turn to dust.

    ### Wind, and gusts

    - **Wind** pushes every speck the same way, so it's one number for all of them.
    - **Gusts** push each speck by *where it is*, so they pull the dust into wisps.

    Dust that has just left is slow, so it's still close to the word. That's why the word stays sharp while its edge is dissolving.
    """

    static let tryThis = """
    ### Try this

    1. Type your own **Word**.
    2. Set **Wind** to **-1**, or to **0** so it only drifts.
    3. Set **Lifetime** to **0.5** to keep the dust close, or **5** for long streamers.
    4. Swap **Word** for a **Torus Geometry**, or any other Geometry, and dissolve that.
    """
}
