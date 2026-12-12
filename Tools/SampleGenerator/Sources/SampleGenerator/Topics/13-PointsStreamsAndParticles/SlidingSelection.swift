import Fabric
import simd

/// A band sweeping through a cloud of points, coloring whatever is inside it.
/// From the older "Streams 01 - Sliding Selection".
@MainActor
enum SlidingSelection: SampleLesson
{
    static let fileName = "01 - Sliding Selection.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        // Row 0: the cloud, which of its points are in the band, and their colors
        let cloud = sample.add(RandomStreamNode(context: context, strategy: PortType.Vector3), column: 0, row: 0, named: "Random Positions")
        sample.set(cloud, "inputCount", to: 200_000)
        sample.set(cloud, "inputMinimum", to: simd_float3(-1.0, -0.6, -0.5))
        sample.set(cloud, "inputMaximum", to: simd_float3(1.0, 0.6, 0.5))
        let apart = sample.add(StreamVectorDecomposeNode(context: context, strategy: PortType.Vector3), column: 1, row: 0, named: "Split into X, Y, Z")
        let inside = sample.add(StreamRangeNode(context: context), column: 3, row: 0, named: "Inside the Band?")
        let colors = sample.add(StreamSelectNode(context: context, sources: ["a": .value, "b": .value], initialStrategy: PortType.Vector4.rawValue), column: 4, row: 0, named: "Pick a Color")
        sample.set(colors, "inputAValue", to: simd_float4(0.45, 0.16, 0.03, 1.0))
        sample.set(colors, "inputBValue", to: simd_float4(0.02, 0.06, 0.2, 1.0))

        // Rows 1 and 2: where the band is
        let sweep = sample.add(NumberLFONode(context: context), column: 0, row: 1, named: "Sweep")
        sample.set(sweep, "inputPeriod", to: Float(8.0))
        let bandWidth = sample.add(PassThroughNode<Float>(context: context), column: 0, row: 2, named: "Band Width")
        sample.set(bandWidth, "input", to: Float(0.4))
        let bandStart = sample.addMathExpression("sweep * (2 - width) - 1", column: 1, row: 1, named: "Band Start")
        let bandEnd = sample.addMathExpression("start + width", column: 2, row: 1, named: "Band End")

        // Positions and colors become points, drawn as glowing dots that turn
        let points = sample.add(ComposePointsNode(context: context), column: 4, row: 1, named: "Positions to Points")
        let coloredPoints = sample.add(SetPointAttributeNode(context: context), column: 5, row: 0, named: "Give Them Colors")
        let dots = sample.addDiscs(at: sample.port(coloredPoints, "outputPoints"), color: simd_float4(1.0, 1.0, 1.0, 1.0), pointSize: 4.0, glowing: true, column: 6, row: 0, named: "Cloud")

        let spin = sample.add(NumberIntegralNode(context: context), column: 5, row: 2, named: "Degrees per Second")
        sample.set(spin, "inputNumber", to: Float(8.0))
        let turn = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 6, row: 2, named: "Turn")

        sample.connect(cloud, "outputStream", to: apart, "inputStream")
        sample.connect(apart, "outputX", to: inside, "inputA")
        sample.connect(inside, "outputStream", to: colors, "inputCondition")
        sample.connect(sweep, "outputValue", to: bandStart, "sweep")
        sample.connect(bandWidth, "output", to: bandStart, "width")
        sample.connect(bandStart, "result", to: bandEnd, "start")
        sample.connect(bandWidth, "output", to: bandEnd, "width")
        sample.connect(bandStart, "result", to: inside, "inputMinimumValue")
        sample.connect(bandEnd, "result", to: inside, "inputMaximumValue")
        sample.connect(cloud, "outputStream", to: points, "inputPositions")
        sample.connect(points, "outputPoints", to: coloredPoints, "inputPoints")
        sample.connect(colors, "outputStream", to: coloredPoints, "inputStream")
        sample.connect(spin, "outputNumber", to: turn, "inputX")
        sample.connect(spin, "outputNumber", to: turn, "inputY")
        sample.connect(turn, "outputOrientation", to: dots, "inputOrientation")

        sample.publishControl(bandWidth, "input", as: "Band Width")
        sample.publishControl(sweep, "inputPeriod", as: "Sweep Time (secs)")
        sample.publishControl(colors, "inputAValue", as: "Inside Color")
        sample.publishControl(colors, "inputBValue", as: "Outside Color")
        sample.publishControl(inside, "inputInvert", as: "Swap Inside and Outside")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Sliding Selection

    200,000 points, and every frame each one is asked the same question: **are you inside the band?**

    ### A yes or no for every point

    1. **Random Positions** makes the cloud.
    2. **Split into X, Y, Z** takes the positions apart. We only need *X*, how far left or right.
    3. **Inside the Band?** (*Stream Range*) answers **yes** where X is between *Minimum* and *Maximum*, and **no** everywhere else.
    4. **Pick a Color** (*Stream Select*) gives every *yes* one color and every *no* the other.

    ### Select or remove?

    No point is ever removed. They all get drawn, and only the color differs. To really drop the others, use **Stream Compact**. If you do, send *every* stream that belongs to a point through it with the same yes-or-no list, so position and color still match up.
    """

    static let tryThis = """
    ### Try this

    1. Change **Band Width**, or switch on **Swap Inside and Outside**.
    2. Wire *Y* instead of *X* into **Inside the Band?**. Now the band runs the other way.
    3. Use the yes-or-no list for size instead: make a second **Stream Select** with the type **Float**, and a second **Points Set Attribute** set to **Size**.
    4. Swap the random cloud for a shape: **Points on Geometry** scatters points over any mesh.
    """
}
