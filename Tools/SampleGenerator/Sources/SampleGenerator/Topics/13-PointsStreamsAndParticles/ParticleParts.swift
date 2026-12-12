import Fabric
import simd

/// What every particle sample has in common: the loop that keeps particles from
/// frame to frame, and how they are drawn.
@MainActor
enum ParticleParts
{
    /// A glow's colors when a particle is new and when it is about to go.
    struct GlowColors
    {
        let young: simd_float4
        let old: simd_float4
    }

    /// How much time passes per frame, in seconds. Every push and every step is scaled by it.
    static func addStep(_ sample: SampleBuilder, column: Int, row: Int) -> PassThroughNode<Float>
    {
        let step = sample.add(PassThroughNode<Float>(context: sample.context), column: column, row: row, named: "Time Step")
        sample.set(step, "input", to: Float(1.0) / 60.0)
        return step
    }

    static func addNumber(_ sample: SampleBuilder, _ value: Float, column: Int, row: Int, named friendlyName: String) -> PassThroughNode<Float>
    {
        let number = sample.add(PassThroughNode<Float>(context: sample.context), column: column, row: row, named: friendlyName)
        sample.set(number, "input", to: value)
        return number
    }

    /// Random vectors, new ones every frame: where particles are born, or how they set off.
    static func addRandomVectors(_ sample: SampleBuilder, from minimum: simd_float3, to maximum: simd_float3, seed: Int, column: Int, row: Int, named friendlyName: String) -> RandomStreamNode
    {
        let random = sample.add(RandomStreamNode(context: sample.context, strategy: PortType.Vector3), column: column, row: row, named: friendlyName)
        sample.set(random, "inputSeed", to: seed)
        sample.set(random, "inputEveryFrame", to: true)
        sample.set(random, "inputMinimum", to: minimum)
        sample.set(random, "inputMaximum", to: maximum)
        return random
    }

    /// Adds this frame's new particles to the ones already alive. Each starts a
    /// little way into its life, so they don't all vanish together.
    static func addBirths(_ sample: SampleBuilder, positions: Fabric.Port, velocities: Fabric.Port, perFrame count: Node, column: Int, row: Int) -> StreamEmitNode
    {
        let ages = sample.add(RandomStreamNode(context: sample.context, strategy: PortType.Float), column: column - 1, row: row + 2, named: "Starting Ages")
        sample.set(ages, "inputSeed", to: 77)
        sample.set(ages, "inputEveryFrame", to: true)
        sample.set(ages, "inputMaximum", to: Float(0.6))
        let births = sample.add(StreamEmitNode(context: sample.context), column: column, row: row, named: "Add the New Ones")

        sample.connect(count, "output", to: ages, "inputCount")
        sample.connect(positions, to: sample.port(births, "inputNew.position.Vector 3"))
        sample.connect(velocities, to: sample.port(births, "inputNew.velocity.Vector 3"))
        sample.connect(ages, "outputStream", to: births, "inputNew.age.Float")
        return births
    }

    /// Velocity + force × step, or position + velocity × step: the one sum behind all of it.
    static func addStepForward(_ sample: SampleBuilder, _ start: Fabric.Port, by change: Fabric.Port, step: Node, column: Int, row: Int, named friendlyName: String) -> Fabric.Port
    {
        let sum = sample.add(StreamMathNode(context: sample.context, sources: ["c": .stream], initialStrategy: PortType.Vector3.rawValue), column: column, row: row, named: friendlyName)
        sample.set(sum, "inputOperation", to: "Multiply Add")
        let scale = sample.addMathExpression("vec3(step, step, step)", column: column, row: row + 1, named: "Step for X, Y and Z")
        sample.connect(change, to: sample.port(sum, "inputA"))
        sample.connect(step, "output", to: scale, "step")
        sample.connect(scale, "result", to: sum, "inputBValue")
        sample.connect(start, to: sample.port(sum, "inputC"))
        return sample.port(sum, "outputStream")
    }

    /// Air: keeps most of the velocity, and loses the rest.
    static func addDrag(_ sample: SampleBuilder, _ velocity: Fabric.Port, keeping fraction: Float, column: Int, row: Int) -> StreamMathNode
    {
        let drag = sample.add(StreamMathNode(context: sample.context, sources: [:], initialStrategy: PortType.Vector3.rawValue), column: column, row: row, named: "Slow Down in Air")
        sample.set(drag, "inputOperation", to: "Multiply")
        sample.set(drag, "inputBValue", to: simd_float3(repeating: fraction))
        sample.connect(velocity, to: sample.port(drag, "inputA"))
        return drag
    }

    /// Ages everyone, drops the old, and sends the rest back round to `births`
    /// for the next frame. Takes three columns.
    static func addAgeAndLoop(_ sample: SampleBuilder, births: StreamEmitNode, position: Fabric.Port, velocity: Fabric.Port, step: Node, lifetime: Node, column: Int, row: Int) -> StreamCompactNode
    {
        let older = sample.add(StreamMathNode(context: sample.context, sources: [:], initialStrategy: PortType.Float.rawValue), column: column, row: row + 2, named: "A Little Older")
        let young = sample.add(StreamCompareNode(context: sample.context, strategy: PortType.Float), column: column + 1, row: row + 2, named: "Still Young Enough?")
        let alive = sample.add(StreamCompactNode(context: sample.context), column: column + 2, row: row, named: "Keep the Living")

        sample.connect(births, "outputStream.age.Float", to: older, "inputA")
        sample.connect(step, "output", to: older, "inputBValue")
        sample.connect(older, "outputStream", to: young, "inputA")
        sample.connect(lifetime, "output", to: young, "inputBValue")
        sample.connect(young, "outputStream", to: alive, "inputKeep")
        sample.connect(position, to: sample.port(alive, "inputStream.position.Vector 3"))
        sample.connect(velocity, to: sample.port(alive, "inputStream.velocity.Vector 3"))
        sample.connect(older, "outputStream", to: alive, "inputStream.age.Float")

        // The wires that go backwards: what's alive now is where the next frame starts
        for stream in ["position.Vector 3", "velocity.Vector 3", "age.Float"]
        {
            sample.connect(alive, "outputStream.\(stream)", to: births, "inputStream.\(stream)")
        }
        return alive
    }

    /// Draws particles as glowing dots that change color as they age. Takes four columns.
    @discardableResult
    static func addAgingGlow(_ sample: SampleBuilder, of alive: StreamCompactNode, lifetime: Node, colors: GlowColors, pointSize: Float, column: Int, row: Int) -> StreamRampNode
    {
        let fraction = sample.add(StreamMathNode(context: sample.context, sources: [:], initialStrategy: PortType.Float.rawValue), column: column, row: row + 1, named: "Age ÷ Lifetime")
        sample.set(fraction, "inputOperation", to: "Divide")
        sample.connect(alive, "outputStream.age.Float", to: fraction, "inputA")
        sample.connect(lifetime, "output", to: fraction, "inputBValue")
        return addGlow(sample, at: sample.port(alive, "outputStream.position.Vector 3"), coloredBy: sample.port(fraction, "outputStream"), colors: colors, pointSize: pointSize, column: column + 1, row: row)
    }

    /// Draws glowing dots, each colored by its own number from 0 to 1. Takes three columns.
    @discardableResult
    static func addGlow(_ sample: SampleBuilder, at positions: Fabric.Port, coloredBy fraction: Fabric.Port, colors: GlowColors, pointSize: Float, column: Int, row: Int) -> StreamRampNode
    {
        let points = sample.add(ComposePointsNode(context: sample.context), column: column, row: row, named: "Positions to Points")
        let ramp = sample.add(StreamRampNode(context: sample.context, initialStrategy: PortType.Vector4.rawValue), column: column, row: row + 1, named: "Color for Each")
        sample.set(ramp, "inputStartValue", to: colors.young)
        sample.set(ramp, "inputEndValue", to: colors.old)
        let colored = sample.add(SetPointAttributeNode(context: sample.context), column: column + 1, row: row, named: "Give Them Colors")
        sample.addDiscs(at: sample.port(colored, "outputPoints"), color: SampleColors.white, pointSize: pointSize, glowing: true, column: column + 2, row: row, named: "Particles")

        sample.connect(positions, to: sample.port(points, "inputPositions"))
        sample.connect(fraction, to: sample.port(ramp, "inputFraction"))
        sample.connect(points, "outputPoints", to: colored, "inputPoints")
        sample.connect(ramp, "outputStream", to: colored, "inputStream")
        return ramp
    }
}
