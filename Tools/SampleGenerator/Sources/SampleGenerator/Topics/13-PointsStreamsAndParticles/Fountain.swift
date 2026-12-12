import Fabric
import simd

/// The smallest particle system that does something: born, pulled down, gone.
@MainActor
enum Fountain: SampleLesson
{
    static let fileName = "10 - Particles, Fountain.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let step = ParticleParts.addStep(sample, column: 0, row: 3)
        let lifetime = ParticleParts.addNumber(sample, 2.4, column: 0, row: 4, named: "Lifetime")
        let perFrame = sample.add(PassThroughNode<Int>(context: context), column: 0, row: 0, named: "New per Frame")
        sample.set(perFrame, "input", to: 120)
        let gravity = ParticleParts.addNumber(sample, 2.6, column: 0, row: 5, named: "Gravity")

        // Born
        let places = ParticleParts.addRandomVectors(sample, from: simd_float3(-0.03, -0.9, -0.03), to: simd_float3(0.03, -0.86, 0.03), seed: 1, column: 1, row: 0, named: "Starting Places")
        let speeds = ParticleParts.addRandomVectors(sample, from: simd_float3(-0.4, 2.3, -0.4), to: simd_float3(0.4, 3.0, 0.4), seed: 2, column: 1, row: 1, named: "Starting Speeds")
        sample.connect(perFrame, "output", to: places, "inputCount")
        sample.connect(perFrame, "output", to: speeds, "inputCount")
        let births = ParticleParts.addBirths(sample, positions: sample.port(places, "outputStream"), velocities: sample.port(speeds, "outputStream"), perFrame: perFrame, column: 2, row: 0)

        // Pulled down, then moved
        let fall = sample.addMathExpression("vec3(0, -gravity * step, 0)", column: 2, row: 1, named: "Gravity's Pull This Frame")
        sample.connect(gravity, "output", to: fall, "gravity")
        sample.connect(step, "output", to: fall, "step")
        let pulled = sample.add(StreamMathNode(context: context, sources: [:], initialStrategy: PortType.Vector3.rawValue), column: 3, row: 0, named: "Speed + Gravity")
        sample.connect(births, "outputStream.velocity.Vector 3", to: pulled, "inputA")
        sample.connect(fall, "result", to: pulled, "inputBValue")
        let moved = ParticleParts.addStepForward(sample, sample.port(births, "outputStream.position.Vector 3"), by: sample.port(pulled, "outputStream"), step: step, column: 4, row: 0, named: "Place + Speed")

        // Gone when old, or round again
        let alive = ParticleParts.addAgeAndLoop(sample, births: births, position: moved, velocity: sample.port(pulled, "outputStream"), step: step, lifetime: lifetime, column: 4, row: 0)
        let colors = ParticleParts.addAgingGlow(sample, of: alive, lifetime: lifetime, colors: ParticleParts.GlowColors(young: simd_float4(0.35, 0.6, 1.0, 1.0), old: simd_float4(0.02, 0.05, 0.25, 1.0)), pointSize: 5.0, column: 7, row: 0)

        sample.publishControl(perFrame, "input", as: "New per Frame")
        sample.publishControl(lifetime, "input", as: "Lifetime (secs)")
        sample.publishControl(gravity, "input", as: "Gravity")
        sample.publishControl(colors, "inputStartValue", as: "Young Color")
        sample.publishControl(colors, "inputEndValue", as: "Old Color")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Particles: Fountain

    Water, fire, smoke, snow: all **particles**. Each is only a dot with three facts about it: its **position**, its **velocity** (how fast, and which way) and its **age**. Here there are about 15,000, and the graphics card looks after them all.

    ### A life, one frame at a time

    1. **Born.** **Add the New Ones** (*Stream Emit*) adds 120 new dots to the ones already there, with random speeds.
    2. **Pulled.** *Speed + Gravity* makes each a little faster downwards.
    3. **Moved.** *Place + Speed* moves each a little way along.
    4. **Older.** A sixtieth of a second is added to every age.
    5. **Gone.** **Keep the Living** (*Stream Compact*) drops the ones that are too old.

    Then the survivors go **back to step 1**. Follow the three wires that run backwards: next frame starts from where this one ended.

    ### Nobody draws the curve

    Dots go up, slow down, and fall. There's no curve in this graph anywhere. It's what happens when you add a little gravity 60 times a second.

    > **Time Step** is how many seconds one frame stands for. It's 1/60, for a screen that draws 60 times a second.
    """

    static let tryThis = """
    ### Try this

    1. Set **Gravity** to **0.5**, then to **-1**.
    2. Set **New per Frame** to **2000**.
    3. Set **Lifetime** to **0.8**. They vanish before they come down.
    4. Change **Starting Speeds**' *Minimum* and *Maximum* to spray sideways.
    5. Set **Time Step** to **0.004** for slow motion.
    """
}
