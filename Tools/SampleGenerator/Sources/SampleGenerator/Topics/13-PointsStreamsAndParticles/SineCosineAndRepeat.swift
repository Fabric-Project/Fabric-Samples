import Fabric
import simd

/// One wave made two ways: with ready-made stream nodes, and with a few lines
/// of your own code. From the older "Streams 09 - Sine Cosine and Repeat",
/// written before Stream Function existed.
@MainActor
enum SineCosineAndRepeat: SampleLesson
{
    static let fileName = "09 - Sine, Cosine and Repeat.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        addWaveFromNodes(sample)
        addWaveFromCode(sample)

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    /// Rows 0 to 3: index → turns → angle → sine, and what's left of the turn → color.
    private static func addWaveFromNodes(_ sample: SampleBuilder)
    {
        let context = sample.context

        func addMath(_ name: String, _ operation: String, _ value: Float, plus addend: Float = 0.0, column: Int, row: Int) -> StreamMathNode
        {
            let math = sample.add(StreamMathNode(context: context), column: column, row: row, named: name)
            sample.set(math, "inputOperation", to: operation)
            sample.set(math, "inputBValue", to: value)
            sample.set(math, "inputCValue", to: addend)
            return math
        }

        let count = sample.add(StreamBroadcastNode(context: context), column: 0, row: 0, named: "256 Points")
        sample.set(count, "inputCount", to: 256)
        let along = sample.add(StreamIndexNode(context: context), column: 1, row: 0, named: "0–1 Along the Line")
        let speed = sample.add(NumberIntegralNode(context: context), column: 1, row: 1, named: "Turns per Second")
        sample.set(speed, "inputNumber", to: Float(0.4))

        let turns = addMath("Turns", "Multiply Add", 4.0, column: 2, row: 0)
        let angle = addMath("Turns to Radians", "Multiply", 2.0 * Float.pi, column: 3, row: 0)
        let sine = sample.add(StreamFunctionNode(context: context), column: 4, row: 0, named: "Sine")
        let height = addMath("Wave Height", "Multiply", 0.3, column: 5, row: 0)

        let across = addMath("0–1 to Across", "Multiply Add", 2.4, plus: -1.2, column: 5, row: 1)
        let repeating = addMath("Repeat Every Turn", "Modulo", 1.0, column: 4, row: 2)
        let colors = sample.add(StreamRampNode(context: context, initialStrategy: PortType.Vector4.rawValue), column: 5, row: 2, named: "Color per Turn")
        sample.set(colors, "inputStartValue", to: simd_float4(0.1, 0.5, 1.0, 1.0))
        sample.set(colors, "inputEndValue", to: simd_float4(1.0, 0.4, 0.1, 1.0))

        let places = sample.add(StreamVectorComposeNode(context: context, strategy: PortType.Vector3), column: 6, row: 0, named: "Places")
        let points = addColoredPoints(sample, column: 7, row: 0, named: "Places and Colors")
        sample.addLine(through: sample.port(points, "outputPoints"), width: 0.03, column: 8, row: 0, named: "Wave from Nodes", position: simd_float3(0.0, 0.45, 0.0))

        sample.connect(count, "outputStream", to: along, "inputStream")
        sample.connect(along, "outputFraction", to: turns, "inputA")
        sample.connect(speed, "outputNumber", to: turns, "inputCValue")
        sample.connect(turns, "outputStream", to: angle, "inputA")
        sample.connect(angle, "outputStream", to: sine, "inputA")
        sample.connect(sine, "outputStream", to: height, "inputA")
        sample.connect(along, "outputFraction", to: across, "inputA")
        sample.connect(turns, "outputStream", to: repeating, "inputA")
        sample.connect(repeating, "outputStream", to: colors, "inputFraction")
        sample.connect(across, "outputStream", to: places, "inputX")
        sample.connect(height, "outputStream", to: places, "inputY")
        sample.connect(places, "outputStream", to: points, "inputPositions")
        sample.connect(colors, "outputStream", to: points, "inputColors")

        sample.publishControl(turns, "inputBValue", as: "Waves Across")
        sample.publishControl(height, "inputBValue", as: "Wave Height")
        sample.publishControl(speed, "inputNumber", as: "Turns per Second")
        sample.publishControl(sine, "inputOperation", as: "Function")
    }

    /// Rows 4 and 5: the same thing in one node.
    private static func addWaveFromCode(_ sample: SampleBuilder)
    {
        let code = sample.add(StreamComputeNode(context: sample.context, settings: StreamComputeSettings(
            inputs: [],
            outputs: [StreamKernelField(name: "position", elementType: .Vector3), StreamKernelField(name: "color", elementType: .Vector4)],
            countSource: "",
            kernelSource: kernelSource)), column: 6, row: 4, named: "Wave in Code")
        sample.set(code, "inputCount", to: 256)
        sample.set(code, "inputParameters", to: simd_float4(4.0, 0.3, 0.4, 0.0))

        let points = addColoredPoints(sample, column: 7, row: 4, named: "Places and Colors")
        sample.addLine(through: sample.port(points, "outputPoints"), width: 0.03, column: 8, row: 4, named: "Wave from Code", position: simd_float3(0.0, -0.45, 0.0))

        sample.connect(code, "outputStream.position.Vector 3", to: points, "inputPositions")
        sample.connect(code, "outputStream.color.Vector 4", to: points, "inputColors")

        sample.publishControl(code, "inputParameters", as: "Code: Waves, Height, Speed")
    }

    private static func addColoredPoints(_ sample: SampleBuilder, column: Int, row: Int, named friendlyName: String) -> ComposePointsNode
    {
        let settings = PointsSettings(hasNormals: false, hasColors: true, hasSizes: false, hasTexcoords: false, hasScales: false, hasRotations: false, customAttributes: [])
        return sample.add(ComposePointsNode(context: sample.context, settings: settings), column: column, row: row, named: friendlyName)
    }

    /// Runs once for each point, all at the same time.
    static let kernelSource = """
    // Parameters: x = waves across, y = wave height, z = turns per second
    void streamCompute(uint id, constant StreamComputeUniforms &uniforms, thread const StreamComputeInputs &inputs, thread StreamComputeOutput &out) {
        float along = float(id) / float(max(uniforms.count - 1u, 1u));
        float turns = along * uniforms.parameters.x + uniforms.time * uniforms.parameters.z;
        float height = sin(turns * 2.0 * M_PI_F) * uniforms.parameters.y;

        out.position = float3(along * 2.4 - 1.2, height, 0.0);
        out.color = mix(float4(0.1, 0.5, 1.0, 1.0), float4(1.0, 0.4, 0.1, 1.0), fract(turns));
    }
    """

    static let introduction = """
    # Sine, Cosine and Repeat

    Two waves that do the same thing. The top one is built from **nodes**. The bottom one is **six lines of code**.

    ### Turns, not degrees

    Think of a spot walking round a circle. Its **height** is the *sine*; how far **sideways** it is, is the *cosine*. One trip round is one **turn**, and one wave.

    1. **Turns** decides how many trips happen along the line, and adds a bit more each second so the wave travels.
    2. Sine wants its angle in **radians**, where one turn is about 6.28.
    3. **Sine** (*Stream Function*) does every point at once.

    ### Repeat

    **Repeat Every Turn** (*Stream Math*, **Modulo** 1) throws away the whole turns and keeps what's left: 0.0, 0.1 … 0.9, then 0.0 again. Here it starts the colors over on each wave. It's how you make anything repeat: stripes, dashes, loops.

    ### Or write it yourself

    **Wave in Code** is a *Stream Compute*. Double-click it to see the code. It runs once for each point, all at the same time.

    Reach for it when a long chain of math nodes gets hard to read. Until then, nodes are easier to poke at.
    """

    static let tryThis = """
    ### Try this

    1. Set **Function** to **Cosine**: the same wave, a quarter turn earlier.
    2. Wire **Repeat Every Turn** into **Wave Height** in place of **Sine**: a sawtooth!
    3. Use *Cosine* for X and *Sine* for Y, and the line rolls up into a circle.
    4. In the code, replace `sin(turns * 2.0 * M_PI_F)` with `abs(fract(turns) * 4.0 - 2.0) - 1.0` for a triangle wave.

    > **Tangent** shoots off to infinity twice every turn. Keep it in check with a **Stream Clamp** before using it as a position.
    """
}
