import Fabric
import simd

/// Six corners read at 300 places: a smooth line that borrows their shape.
/// From the older "Streams 05 - Borrow a Silhouette".
@MainActor
enum BorrowASilhouette: SampleLesson
{
    static let fileName = "05 - Borrow a Silhouette.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let corners = sample.addMathExpression("""
        out values = [
            vec3(-1.1, -0.4, 0), vec3(-0.8, 0.4, 0), vec3(-0.2, 0.2, 0),
            vec3(0.1, 0.65, 0), vec3(0.7, -0.5, 0), vec3(1.1, 0, 0)
        ]
        """, column: 0, row: 0, named: "Six Corners")
        let cornerStream = sample.add(ArrayToStreamNode(context: context, strategy: PortType.Vector3), column: 1, row: 0, named: "To the Graphics Card")

        let linePoints = sample.add(StreamBroadcastNode(context: context), column: 1, row: 1, named: "300 Places to Read")
        sample.set(linePoints, "inputCount", to: 300)
        let fractions = sample.add(StreamIndexNode(context: context), column: 2, row: 1, named: "0–1 Along the Line")

        func addReading(_ name: String, _ interpolation: String, row: Int) -> StreamInterpolateNode
        {
            let reading = sample.add(StreamInterpolateNode(context: context, positionSource: .stream, initialStrategy: PortType.Vector3.rawValue), column: 3, row: row, named: name)
            sample.set(reading, "inputInterpolation", to: interpolation)
            sample.connect(cornerStream, "outputStream", to: reading, "inputSource")
            sample.connect(fractions, "outputFraction", to: reading, "inputPosition")
            return reading
        }

        let straight = addReading("Straight", "Linear", row: 0)
        let smooth = addReading("Smooth", "B-Spline", row: 1)

        let breathe = sample.add(NumberLFONode(context: context), column: 3, row: 2, named: "Back and Forth")
        sample.set(breathe, "inputPeriod", to: Float(5.0))
        let blend = sample.add(StreamBlendNode(context: context, initialStrategy: PortType.Vector3.rawValue), column: 4, row: 0, named: "Straight to Smooth")

        let curve = sample.add(ComposePointsNode(context: context), column: 5, row: 0, named: "Curve Points")
        sample.addLine(through: sample.port(curve, "outputPoints"), width: 0.02, column: 6, row: 0, named: "Curve")

        let cornerPoints = sample.add(ComposePointsNode(context: context), column: 5, row: 2, named: "Corner Points")
        sample.addDiscs(at: sample.port(cornerPoints, "outputPoints"), color: simd_float4(1.0, 0.35, 0.1, 1.0), pointSize: 22.0, column: 6, row: 2, named: "Corners")

        sample.connect(corners, "values", to: cornerStream, "inputArray")
        sample.connect(linePoints, "outputStream", to: fractions, "inputStream")
        sample.connect(straight, "outputStream", to: blend, "inputSource")
        sample.connect(smooth, "outputStream", to: blend, "inputTarget")
        sample.connect(breathe, "outputValue", to: blend, "inputAmountValue")
        sample.connect(blend, "outputStream", to: curve, "inputPositions")
        sample.connect(cornerStream, "outputStream", to: cornerPoints, "inputPositions")

        sample.publishControl(linePoints, "inputCount", as: "Line Points")
        sample.publishControl(straight, "inputInterpolation", as: "First Reading")
        sample.publishControl(smooth, "inputInterpolation", as: "Second Reading")
        sample.publishControl(breathe, "inputPeriod", as: "Back and Forth (secs)")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Borrow a Silhouette

    The orange dots are **six** corners. The white line has **300** points. It has no shape of its own: it *reads* its shape from the corners.

    ### Reading between the lines

    1. **300 Places to Read** is simply a list that's 300 long. What's in it doesn't matter.
    2. **0–1 Along the Line** (*Stream Index*) numbers them, from 0 at the start to 1 at the end.
    3. **Straight** and **Smooth** (*Stream Interpolate*) look up the six corners at each of those 300 fractions. 0 is the first corner and 1 the last. What happens *between* corners is up to **Interpolation**:
       - **Nearest** jumps to the closest corner.
       - **Linear** walks in a straight line.
       - **Cubic** curves, and passes *through* every corner.
       - **B-Spline** curves more softly, and only passes *near* them.
    4. **Straight to Smooth** blends the two. Every frame, 300 points slide between two shapes.

    ### Two lists can only blend if they're the same length

    Reading both at the same 300 places is what makes the blend possible. It's how you morph between any two lines.
    """

    static let tryThis = """
    ### Try this

    1. Set **Second Reading** to **Cubic**, then **Nearest**.
    2. Set **Line Points** to **8**, then **20**.
    3. Morph between two *different* shapes: copy **Six Corners** and its stream, change the copy, and wire it into **Smooth**.
    4. Read a hand: use **Hand Tracking**'s finger points as the corners for a smooth finger.

    > The places are evenly spread by *corner*, not by *length*. *Distance Along a Line* shows how to measure length.
    """
}
