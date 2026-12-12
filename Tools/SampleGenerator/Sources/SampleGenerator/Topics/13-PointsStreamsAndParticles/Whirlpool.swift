import Fabric
import simd

/// One cloud that never dies, stirred by a vortex that wanders through it.
@MainActor
enum Whirlpool: SampleLesson
{
    static let fileName = "12 - Particles, Whirlpool.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let step = ParticleParts.addStep(sample, column: 1, row: 4)

        // The cloud as it starts: spread out, and standing still
        let places = sample.add(RandomStreamNode(context: context, strategy: PortType.Vector3), column: 0, row: 0, named: "Scattered to Begin With")
        sample.set(places, "inputCount", to: 80_000)
        sample.set(places, "inputMinimum", to: simd_float3(-1.6, -0.9, -0.4))
        sample.set(places, "inputMaximum", to: simd_float3(1.6, 0.9, 0.4))
        let stillness = sample.add(StreamBroadcastNode(context: context, strategy: PortType.Vector3), column: 0, row: 1, named: "Standing Still")
        sample.set(stillness, "inputCount", to: 80_000)

        // Two memories: where everyone was, and how fast they were going
        let position = sample.add(StreamFeedbackNode(context: context, strategy: PortType.Vector3), column: 1, row: 0, named: "Where They Were")
        let velocity = sample.add(StreamFeedbackNode(context: context, strategy: PortType.Vector3), column: 1, row: 1, named: "How Fast They Were Going")
        sample.connect(places, "outputStream", to: position, "inputInitial")
        sample.connect(stillness, "outputStream", to: velocity, "inputInitial")

        // The spoon that stirs
        let clock = sample.addClock(rate: 0.5, column: 0, row: 3, named: "Clock")
        let center = sample.addMathExpression("vec3(sin(time) * 0.9, sin(time * 1.7) * 0.35, 0)", column: 1, row: 3, named: "Wandering Center")
        let vortex = sample.add(StreamVortexNode(context: context), column: 2, row: 0, named: "Whirlpool")
        sample.set(vortex, "inputAxis", to: simd_float3(0.0, 0.0, 1.0))
        sample.set(vortex, "inputStrength", to: Float(1.3))
        sample.set(vortex, "inputPull", to: Float(1.6))
        sample.connect(clock, "outputNumber", to: center, "time")
        sample.connect(center, "result", to: vortex, "inputCenter")
        sample.connect(position, "outputStream", to: vortex, "inputPositions")

        // A breath of turbulence keeps it from packing into a point
        let ripples = sample.add(StreamNoiseNode(context: context), column: 2, row: 2, named: "Ripples")
        sample.set(ripples, "inputFrequency", to: Float(2.2))
        sample.set(ripples, "inputAmplitude", to: Float(1.2))
        sample.connect(position, "outputStream", to: ripples, "inputPositions")
        sample.connect(clock, "outputNumber", to: ripples, "inputTime")

        let stirred = ParticleParts.addStepForward(sample, sample.port(velocity, "outputStream"), by: sample.port(vortex, "outputForce"), step: step, column: 3, row: 0, named: "Speed + Whirlpool")
        let rippled = ParticleParts.addStepForward(sample, stirred, by: sample.port(ripples, "outputNoise"), step: step, column: 4, row: 0, named: "… + Ripples")
        let slowed = ParticleParts.addDrag(sample, rippled, keeping: 0.975, column: 5, row: 0)
        let moved = ParticleParts.addStepForward(sample, sample.port(position, "outputStream"), by: sample.port(slowed, "outputStream"), step: step, column: 6, row: 0, named: "Place + Speed")
        sample.connect(sample.port(slowed, "outputStream"), to: sample.port(velocity, "inputStream"))
        sample.connect(moved, to: sample.port(position, "inputStream"))

        // Color by speed: how long each velocity is, compared with standing still
        let speed = sample.add(StreamPairwiseDistanceNode(context: context, strategy: PortType.Vector3), column: 6, row: 2, named: "How Fast Is Each?")
        sample.connect(slowed, "outputStream", to: speed, "inputA")
        sample.connect(stillness, "outputStream", to: speed, "inputB")
        let colors = ParticleParts.addGlow(sample, at: moved, coloredBy: sample.port(speed, "outputDistances"), colors: ParticleParts.GlowColors(young: simd_float4(0.02, 0.06, 0.2, 1.0), old: simd_float4(0.5, 0.3, 0.12, 1.0)), pointSize: 3.0, column: 7, row: 0)

        sample.publishControl(vortex, "inputStrength", as: "Whirlpool Strength")
        sample.publishControl(vortex, "inputPull", as: "Pull Inward")
        sample.publishControl(vortex, "inputRadius", as: "Whirlpool Reach")
        sample.publishControl(ripples, "inputAmplitude", as: "Ripples")
        sample.publishControl(position, "inputReset", as: "Start Over")
        sample.publishControl(colors, "inputStartValue", as: "Slow Color")
        sample.publishControl(colors, "inputEndValue", as: "Fast Color")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Particles: Whirlpool

    80,000 dots, and nobody is born or dies. It's one cloud, stirred by a spoon you can't see.

    ### Remembering

    *Fountain*'s particles come out of a loop that starts **empty**. This cloud has to start **somewhere**, so each memory is a **Stream Feedback**. It sends out its *Initial* on the very first frame, and after that, whatever you sent back to it last frame.

    There are two: **Where They Were** and **How Fast They Were Going**.

    ### Two forces, added one after the other

    - **Whirlpool** (*Stream Vortex*) pushes everything **round** its center, and *Pull* draws it **in**. The center wanders, so the whole cloud is always chasing it.
    - **Ripples** (*Stream Noise*) adds a little disorder. Without it the cloud packs down to a neat ball.

    You can add as many forces as you like. Each is one more sum in the chain: speed + this, + this, + this.

    ### Color tells a story

    Slow dots are blue, fast ones gold. Nothing new is needed for that: **How Fast Is Each?** already knows.
    """

    static let tryThis = """
    ### Try this

    1. Turn **Start Over** on and off again.
    2. Set **Pull Inward** to **-0.5**. Everyone gets flung out. Then **Start Over**.
    3. Set **Whirlpool Strength** to **-3** to stir the other way.
    4. Set **Ripples** to **0**, then to **4**.
    5. Set **Whirlpool Reach** to **0.7**. Now only dots close by feel it. (0 means it reaches everyone.)
    6. Stir it yourself: wire a **Cursor** into **Wandering Center**'s place.
    """
}
