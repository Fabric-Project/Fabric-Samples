import Fabric
import simd

/// A color that runs evenly along a bumpy line, however uneven its points.
/// From the older "Streams 03 - Distance Along a Line".
@MainActor
enum DistanceAlongALine: SampleLesson
{
    static let fileName = "03 - Distance Along a Line.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let corners = sample.addMathExpression("""
        out values = [
            vec3(-1.1, -0.4, 0), vec3(-0.95, 0.45, 0), vec3(-0.7, 0.1, 0),
            vec3(0, 0.6, 0), vec3(0.2, -0.5, 0), vec3(1.1, 0.2, 0)
        ]
        """, column: 0, row: 0, named: "Six Corners")
        let cornerStream = sample.add(ArrayToStreamNode(context: context, strategy: PortType.Vector3), column: 1, row: 0, named: "To the Graphics Card")

        let previous = sample.add(StreamOffsetNode(context: context, strategy: PortType.Vector3), column: 2, row: 1, named: "The Corner Before")
        sample.set(previous, "inputOffset", to: -1)
        sample.set(previous, "inputEnds", to: "Clamp")
        let steps = sample.add(StreamPairwiseDistanceNode(context: context, strategy: PortType.Vector3), column: 3, row: 0, named: "Length of Each Step")
        let travelled = sample.add(StreamScanNode(context: context), column: 4, row: 0, named: "Distance So Far")
        let total = sample.add(StreamReduceNode(context: context), column: 4, row: 1, named: "Whole Length")
        let fraction = sample.add(StreamMathNode(context: context, sources: ["b": .stream], initialStrategy: PortType.Float.rawValue), column: 5, row: 0, named: "So Far ÷ Whole")
        sample.set(fraction, "inputOperation", to: "Divide")

        let colors = sample.add(StreamRampNode(context: context, initialStrategy: PortType.Vector4.rawValue), column: 6, row: 0, named: "Start to End Color")
        sample.set(colors, "inputStartValue", to: simd_float4(0.05, 0.5, 1.0, 1.0))
        sample.set(colors, "inputEndValue", to: simd_float4(1.0, 0.2, 0.05, 1.0))

        let points = sample.add(ComposePointsNode(context: context), column: 6, row: 1, named: "Corners to Points")
        let coloredPoints = sample.add(SetPointAttributeNode(context: context), column: 7, row: 0, named: "Give Them Colors")
        sample.addLine(through: sample.port(coloredPoints, "outputPoints"), width: 0.07, column: 8, row: 0, named: "Line")

        sample.connect(corners, "values", to: cornerStream, "inputArray")
        sample.connect(cornerStream, "outputStream", to: previous, "inputStream")
        sample.connect(cornerStream, "outputStream", to: steps, "inputA")
        sample.connect(previous, "outputStream", to: steps, "inputB")
        sample.connect(steps, "outputDistances", to: travelled, "inputStream")
        sample.connect(steps, "outputDistances", to: total, "inputStream")
        sample.connect(travelled, "outputStream", to: fraction, "inputA")
        sample.connect(total, "outputStream", to: fraction, "inputB")
        sample.connect(fraction, "outputStream", to: colors, "inputFraction")
        sample.connect(cornerStream, "outputStream", to: points, "inputPositions")
        sample.connect(points, "outputPoints", to: coloredPoints, "inputPoints")
        sample.connect(colors, "outputStream", to: coloredPoints, "inputStream")

        sample.publishControl(colors, "inputStartValue", as: "Start Color")
        sample.publishControl(colors, "inputEndValue", as: "End Color")
        sample.publishControl(colors, "inputOperation", as: "Easing")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Distance Along a Line

    Six corners, some close together and some far apart. We want a color that changes **evenly** from one end to the other.

    ### Why not just count corners?

    Corner 3 of 6 is *not* halfway along: the steps are different lengths. We have to measure.

    1. **The Corner Before** (*Stream Offset*, -1) slides the list along by one. Now every corner sits next to its neighbour. *Clamp* keeps the first one in place, so it's compared to itself.
    2. **Length of Each Step** measures from each corner to the one before. The first is 0.
    3. **Distance So Far** (*Stream Sum*) is a running total.
    4. **Whole Length** (*Stream Reduce*) adds up every step.
    5. **So Far ÷ Whole** runs from exactly 0 at the start to exactly 1 at the end.

    Anything from **0 to 1 along the line** is gold: use it for color, width, timing or texture.
    """

    static let tryThis = """
    ### Try this

    1. Edit the corners inside **Six Corners**, or add more.
    2. Change **Easing** to **Bounce** or **Sine**.
    3. Wire the fraction into the line's *width* too: **Points Compose** with **Sizes** on in its Settings.
    4. Draw the line on over time: wire an **LFO** into **Points to Line Geometry**'s *Trim End*.

    > This works for **one** line. With several strokes in the same points, the running total would need to start again at each one.
    """
}
