import Fabric
import simd

/// A steady stream meets two moving balls: one draws it in, one pushes it away.
@MainActor
enum PushAndPull: SampleLesson
{
    static let fileName = "14 - Particles, Push and Pull.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let step = ParticleParts.addStep(sample, column: 0, row: 3)
        let lifetime = ParticleParts.addNumber(sample, 4.5, column: 0, row: 4, named: "Lifetime")
        let perFrame = sample.add(PassThroughNode<Int>(context: context), column: 0, row: 0, named: "New per Frame")
        sample.set(perFrame, "input", to: 250)

        // A wall of dots flowing in from the left
        let places = ParticleParts.addRandomVectors(sample, from: simd_float3(-2.1, -0.95, -0.1), to: simd_float3(-2.0, 0.95, 0.1), seed: 1, column: 1, row: 0, named: "Left Edge")
        let speeds = ParticleParts.addRandomVectors(sample, from: simd_float3(0.9, -0.02, -0.02), to: simd_float3(1.05, 0.02, 0.02), seed: 2, column: 1, row: 1, named: "Flowing Right")
        sample.connect(perFrame, "output", to: places, "inputCount")
        sample.connect(perFrame, "output", to: speeds, "inputCount")
        let births = ParticleParts.addBirths(sample, positions: sample.port(places, "outputStream"), velocities: sample.port(speeds, "outputStream"), perFrame: perFrame, column: 2, row: 0)

        // Two balls that move, each the center of its own force
        let clock = sample.addClock(rate: 0.7, column: 0, row: 6, named: "Clock")
        let balls: [(name: String, path: String, color: simd_float4, strength: Float, radius: Float)] = [
            ("Pull", "vec3(-0.5 + sin(time) * 0.35, cos(time) * 0.5, 0)", SampleColors.orange, 2.6, 0.8),
            ("Push", "vec3(0.75 + sin(time * 1.3) * 0.3, sin(time * 0.9) * 0.55, 0)", SampleColors.white, -9.0, 0.45),
        ]
        var velocity = sample.port(births, "outputStream.velocity.Vector 3")
        for (index, ball) in balls.enumerated()
        {
            let row = 6 + index
            let path = sample.addMathExpression(ball.path, column: 1, row: row, named: "\(ball.name) Ball's Path")
            let look = sample.addColorMaterial(ball.color, column: 2, row: row, named: "\(ball.name) Color")
            let marker = sample.addDot(radius: 0.05, look: look, column: 3, row: row, named: "\(ball.name) Ball")
            let force = sample.add(StreamAttractorNode(context: context), column: 3 + index, row: 2, named: "\(ball.name) Force")
            sample.set(force, "inputStrength", to: ball.strength)
            sample.set(force, "inputRadius", to: ball.radius)
            sample.connect(clock, "outputNumber", to: path, "time")
            sample.connect(path, "result", to: marker, "inputPosition")
            sample.connect(path, "result", to: force, "inputCenter")
            sample.connect(births, "outputStream.position.Vector 3", to: force, "inputPositions")
            velocity = ParticleParts.addStepForward(sample, velocity, by: sample.port(force, "outputForce"), step: step, column: 4 + index, row: 0, named: index == 0 ? "Speed + Pull" : "… + Push")
            sample.publishControl(force, "inputStrength", as: "\(ball.name) Strength")
            sample.publishControl(force, "inputRadius", as: "\(ball.name) Reach")
        }

        let moved = ParticleParts.addStepForward(sample, sample.port(births, "outputStream.position.Vector 3"), by: velocity, step: step, column: 6, row: 0, named: "Place + Speed")
        let alive = ParticleParts.addAgeAndLoop(sample, births: births, position: moved, velocity: velocity, step: step, lifetime: lifetime, column: 6, row: 0)
        ParticleParts.addAgingGlow(sample, of: alive, lifetime: lifetime, colors: ParticleParts.GlowColors(young: simd_float4(0.1, 0.35, 0.6, 1.0), old: simd_float4(0.3, 0.05, 0.3, 1.0)), pointSize: 3.5, column: 9, row: 0)

        sample.publishControl(clock, "inputNumber", as: "Ball Speed")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Particles: Push and Pull

    Dots stream in from the left. Two balls drift about in their way.

    - The **orange** ball *pulls*. Dots passing near it bend inwards, and some swing right round.
    - The **white** ball *pushes*. Dots part around it, like water round a stone.

    Both are the same node, a **Stream Attractor**. One has a **positive** *Strength*, the other a **negative** one.

    ### Reach

    Each force fades to nothing at its **Reach**. Dots further away than that don't notice the ball at all. With a *Radius* of **0** a force never fades, and pulls on everything, everywhere.

    ### The forces move, the dots don't follow

    Each ball's position goes to two places: to the little disc you see, and to the **Center** of its force. Move the center and the flow has to find a new way through.

    ### No drag here

    Nothing slows these dots down, so what they gain from a ball, they keep. That's why they leave the orange ball in streaks.
    """

    static let tryThis = """
    ### Try this

    1. Set **Pull Strength** to **8**, then to **-8**.
    2. Set **Push Reach** to **1**.
    3. Set **Ball Speed** to **0** and watch the flow settle.
    4. Put your hand in the water: wire a **Cursor** into the Push ball's place.
    5. Swap the Pull force for a **Stream Vortex**.
    """
}
