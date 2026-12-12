import Fabric
import simd

/// A list of levels as bars and a line. Starts on a made-up signal; one wire makes it real sound.
/// From the older "Streams 07 - Signal as Structure".
@MainActor
enum SignalAsStructure: SampleLesson
{
    static let fileName = "07 - Signal as Structure.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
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

        let clock = sample.add(CurrentTimeNode(context: context), column: 0, row: 0, named: "Clock")
        let madeUp = sample.addMathExpression("[0.45 + 0.4 * sin(seconds * 2 + i * 0.6) * cos(seconds * 0.7 + i * 0.25) for i in 0..<24]", column: 1, row: 0, named: "Made-up Signal")

        let sound = sample.add(AudioSpectrumNode(context: context), column: 1, row: 2, named: "Sound (Not Wired Yet)")
        sample.set(sound, "inputBands", to: 24)
        sample.set(sound, "inputSensitivity", to: Float(0.7))
        sample.set(sound, "inputSmoothing", to: Float(0.6))

        let levels = sample.add(ArrayToStreamNode(context: context, strategy: PortType.Float), column: 2, row: 0, named: "Levels")

        // Across comes from the list's own length, so any number of bands fits
        let along = sample.add(StreamIndexNode(context: context), column: 3, row: 1, named: "0–1 Along the List")
        let across = addMath("0–1 to Across", "Multiply Add", 2.6, plus: -1.3, column: 4, row: 1)
        let middles = addMath("Half the Height, Down a Bit", "Multiply Add", 0.5, plus: -0.5, column: 4, row: 0)
        let tops = addMath("Full Height, Down a Bit", "Multiply Add", 1.0, plus: -0.45, column: 4, row: 2)

        let barPlaces = sample.add(StreamVectorComposeNode(context: context, strategy: PortType.Vector3), column: 5, row: 0, named: "Bar Places")
        let barWidth = sample.add(StreamBroadcastNode(context: context), column: 4, row: 3, named: "Bar Width")
        sample.set(barWidth, "inputValue", to: Float(0.07))
        let barSizes = sample.add(StreamVectorComposeNode(context: context, strategy: PortType.Vector3), column: 5, row: 1, named: "Bar Sizes")
        let placements = sample.add(StreamTransformComposeNode(context: context), column: 6, row: 0, named: "Places and Sizes")
        let barShape = sample.addBox(width: 1.0, height: 1.0, depth: 1.0, column: 6, row: 1, named: "Bar Shape")
        let barColor = sample.addColorMaterial(simd_float4(0.05, 0.55, 0.9, 1.0), column: 7, row: 1, named: "Bar Color")
        let bars = sample.add(InstancedMeshNode(context: context), column: 8, row: 1, named: "Bars")

        let linePlaces = sample.add(StreamVectorComposeNode(context: context, strategy: PortType.Vector3), column: 5, row: 2, named: "Line Places")
        let linePoints = sample.add(ComposePointsNode(context: context), column: 6, row: 2, named: "Places to Points")
        sample.addLine(through: sample.port(linePoints, "outputPoints"), color: simd_float4(1.0, 0.75, 0.2, 1.0), width: 0.02, column: 7, row: 2, named: "Line", position: simd_float3(0.0, 0.0, 0.1))

        sample.connect(clock, "outputNumber", to: madeUp, "seconds")
        sample.connect(madeUp, "result", to: levels, "inputArray")
        sample.connect(levels, "outputStream", to: along, "inputStream")
        sample.connect(along, "outputFraction", to: across, "inputA")
        sample.connect(levels, "outputStream", to: middles, "inputA")
        sample.connect(levels, "outputStream", to: tops, "inputA")
        sample.connect(across, "outputStream", to: barPlaces, "inputX")
        sample.connect(middles, "outputStream", to: barPlaces, "inputY")
        sample.connect(barWidth, "outputStream", to: barSizes, "inputX")
        sample.connect(levels, "outputStream", to: barSizes, "inputY")
        sample.connect(barWidth, "outputStream", to: barSizes, "inputZ")
        sample.connect(barPlaces, "outputStream", to: placements, "inputPositions")
        sample.connect(barSizes, "outputStream", to: placements, "inputScales")
        sample.connect(placements, "outputTransforms", to: bars, "inputTransforms")
        sample.connect(barShape, "outputGeometry", to: bars, "inputGeometry")
        sample.connect(barColor, "outputMaterial", to: bars, "inputMaterial")
        sample.connect(across, "outputStream", to: linePlaces, "inputX")
        sample.connect(tops, "outputStream", to: linePlaces, "inputY")
        sample.connect(linePlaces, "outputStream", to: linePoints, "inputPositions")

        sample.publishControl(barWidth, "inputValue", as: "Bar Width")
        sample.publishControl(barColor, "inputColor", as: "Bar Color")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Signal as Structure

    A list of 24 levels becomes 24 bars **and** a line. Both are built from the same list, so they always agree.

    ### Make it real sound

    It opens with **Made-up Signal**, so it works without a microphone. To hear the room:

    1. Drag **Sound (Not Wired Yet)**'s *Spectrum* onto **Levels**' *Array*.
    2. macOS asks to use the microphone the first time. Say yes.
    3. Pick your device in the node's *Device Name*, and turn up *Gain* if the bars are short.

    Low notes are on the left, high notes on the right.

    ### Bars that stand on the floor

    A box grows from its **middle**. If you only made it taller, it'd grow down as well as up. So each bar's middle is lifted by **half** its height, and the bottoms stay level.

    ### It counts for itself

    **0–1 Along the List** works out where each bar goes from the length of the list. 8 bands or 100: the row is always the same width.
    """

    static let tryThis = """
    ### Try this

    1. Change the `24` in **Made-up Signal** to **60**, and make **Bar Width** smaller.
    2. Any list works: an **Audio Spectrum**, an OSC message, a column from a CSV file.
    3. Bend the row into a ring: give the angle to two **Stream Function** nodes, *Cosine* for X and *Sine* for Y.
    4. Make the line smooth with **Stream Interpolate**, the way *Borrow a Silhouette* does.
    """
}
