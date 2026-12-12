import Fabric
import simd

/// A moving emitter whose trail is carried off by a field of turbulence.
@MainActor
enum CometInAStorm: SampleLesson
{
    static let fileName = "11 - Particles, Comet in a Storm.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let step = ParticleParts.addStep(sample, column: 0, row: 3)
        let lifetime = ParticleParts.addNumber(sample, 3.0, column: 0, row: 4, named: "Lifetime")
        let perFrame = sample.add(PassThroughNode<Int>(context: context), column: 0, row: 0, named: "New per Frame")
        sample.set(perFrame, "input", to: 400)

        // The emitter: the skin of a ball that flies about
        let clock = sample.addClock(rate: 0.9, column: 0, row: 1, named: "Clock")
        let flight = sample.addMathExpression("translate(vec3(sin(time) * 1.2, sin(time * 2.1) * 0.6, cos(time * 1.3) * 0.5))", column: 1, row: 1, named: "Comet's Flight")
        let comet = sample.addSphere(radius: 0.07, column: 1, row: 0, named: "Comet Shape")
        let frame = sample.add(RenderInfoNode(context: context), column: 1, row: 3, named: "Frame Number")
        let skin = sample.add(PointsOnGeometryNode(context: context), column: 2, row: 0, named: "Points on Its Skin")
        sample.connect(clock, "outputNumber", to: flight, "time")
        sample.connect(comet, "outputGeometry", to: skin, "inputGeometry")
        sample.connect(flight, "result", to: skin, "inputTransform")
        sample.connect(perFrame, "output", to: skin, "inputCount")
        sample.connect(frame, "outputFrameNumber", to: skin, "inputSeed")

        let outward = sample.add(StreamMathNode(context: context, sources: [:], initialStrategy: PortType.Vector3.rawValue), column: 3, row: 1, named: "Gently Outward")
        sample.set(outward, "inputOperation", to: "Multiply")
        sample.set(outward, "inputBValue", to: simd_float3(repeating: 0.12))
        sample.connect(skin, "outputNormals", to: outward, "inputA")
        let births = ParticleParts.addBirths(sample, positions: sample.port(skin, "outputPositions"), velocities: sample.port(outward, "outputStream"), perFrame: perFrame, column: 4, row: 0)

        // The storm: an invisible field of currents that slowly changes
        let storm = sample.add(StreamNoiseNode(context: context), column: 5, row: 0, named: "Storm")
        sample.set(storm, "inputFrequency", to: Float(1.6))
        sample.set(storm, "inputAmplitude", to: Float(1.1))
        let weather = sample.addClock(rate: 0.25, column: 4, row: 1, named: "Changing Weather")
        sample.connect(births, "outputStream.position.Vector 3", to: storm, "inputPositions")
        sample.connect(weather, "outputNumber", to: storm, "inputTime")

        let pushed = ParticleParts.addStepForward(sample, sample.port(births, "outputStream.velocity.Vector 3"), by: sample.port(storm, "outputNoise"), step: step, column: 6, row: 0, named: "Speed + Storm")
        let slowed = ParticleParts.addDrag(sample, pushed, keeping: 0.975, column: 7, row: 0)
        let moved = ParticleParts.addStepForward(sample, sample.port(births, "outputStream.position.Vector 3"), by: sample.port(slowed, "outputStream"), step: step, column: 8, row: 0, named: "Place + Speed")
        let alive = ParticleParts.addAgeAndLoop(sample, births: births, position: moved, velocity: sample.port(slowed, "outputStream"), step: step, lifetime: lifetime, column: 8, row: 0)
        let colors = ParticleParts.addAgingGlow(sample, of: alive, lifetime: lifetime, colors: ParticleParts.GlowColors(young: simd_float4(0.6, 0.32, 0.1, 1.0), old: simd_float4(0.03, 0.0, 0.1, 1.0)), pointSize: 3.5, column: 11, row: 0)

        sample.publishControl(storm, "inputAmplitude", as: "Storm Strength")
        sample.publishControl(storm, "inputFrequency", as: "Storm Detail")
        sample.publishControl(clock, "inputNumber", as: "Comet Speed")
        sample.publishControl(lifetime, "input", as: "Lifetime (secs)")
        sample.publishControl(colors, "inputStartValue", as: "Young Color")
        sample.publishControl(colors, "inputEndValue", as: "Old Color")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Particles: Comet in a Storm

    *Fountain* shows how particles live and die. Here the place they come from **moves**, and the air they fly through is **alive**.

    ### A moving source

    **Points on Its Skin** (*Points on Geometry*) scatters new dots over the surface of a small ball. Its *Transform* flies the ball around, so each frame's dots are born somewhere new. Dots already out there don't follow. They've left home.

    The ball is never drawn. It's only used for its shape.

    *Seed* gets the **Frame Number**, so the random spots are different every frame.

    ### The storm

    **Storm** (*Stream Noise*) fills all of space with invisible currents. Each dot asks, "which way is the wind blowing *right here*?", and gets a push that way. Neighbours get nearly the same answer, so they travel together in ribbons and curls.

    - **Detail**: how small the swirls are.
    - **Strength**: how hard the wind blows.
    - **Changing Weather** slowly turns one storm into another.

    Its *Curl* is on. That makes the currents swirl and never bunch up, like real smoke.

    ### Slow Down in Air

    Every frame each dot keeps 97.5% of its speed. Without that, the wind would push them faster and faster, forever.
    """

    static let tryThis = """
    ### Try this

    1. Set **Storm Strength** to **0**. You see the comet's path, plain.
    2. Set it to **4**.
    3. Set **Storm Detail** to **5** for fine wisps, or **0.5** for big slow waves.
    4. Swap **Comet Shape** for a **Torus Geometry** or a **3D Text Geometry**.
    5. Fly it yourself: wire a **Cursor**'s position into the *translate* instead of the sine waves.
    """
}
