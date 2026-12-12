import Fabric
import simd

/// Tiles of random widths that always fill the row exactly.
/// From the older "Streams 02 - Uneven Tiles".
@MainActor
enum UnevenTiles: SampleLesson
{
    static let fileName = "02 - Uneven Tiles.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        func addMath(_ name: String, _ operation: String, by value: Float? = nil, column: Int, row: Int) -> StreamMathNode
        {
            let math = sample.add(StreamMathNode(context: context, sources: value == nil ? ["b": .stream] : [:], initialStrategy: PortType.Float.rawValue), column: column, row: row, named: name)
            sample.set(math, "inputOperation", to: operation)
            if let value
            {
                sample.set(math, "inputBValue", to: value)
            }
            return math
        }

        let widths = sample.add(RandomStreamNode(context: context), column: 0, row: 0, named: "Random Widths")
        sample.set(widths, "inputCount", to: 15)
        sample.set(widths, "inputSeed", to: 28)
        sample.set(widths, "inputMinimum", to: Float(0.14))

        // Row 0: where each tile's middle is
        let leftEdges = sample.add(StreamScanNode(context: context), column: 1, row: 0, named: "Left Edges")
        sample.set(leftEdges, "inputMode", to: "Exclusive")
        let halfWidths = addMath("Half a Width", "Multiply", by: 0.5, column: 1, row: 1)
        let middles = addMath("Left + Half", "Add", column: 2, row: 0)
        let middlesOfOne = addMath("Middles ÷ Total", "Divide", column: 3, row: 0)
        let middlesAcross = addMath("Stretch to 2.4 Wide", "Multiply", by: 2.4, column: 4, row: 0)
        let middlesCentered = addMath("Center It", "Subtract", by: 1.2, column: 5, row: 0)
        let places = sample.add(StreamVectorComposeNode(context: context, strategy: PortType.Vector3), column: 6, row: 0, named: "Places")

        // Row 1: how wide each tile is, a little less than its slot
        let total = sample.add(StreamReduceNode(context: context), column: 2, row: 1, named: "Total Width")
        let widthsOfOne = addMath("Widths ÷ Total", "Divide", column: 3, row: 1)
        let widthsAcross = addMath("Stretch, with Gaps", "Multiply", by: 2.0, column: 4, row: 1)
        let height = sample.add(StreamBroadcastNode(context: context), column: 5, row: 1, named: "Height")
        sample.set(height, "inputValue", to: Float(0.8))
        let depth = sample.add(StreamBroadcastNode(context: context), column: 5, row: 2, named: "Depth")
        sample.set(depth, "inputValue", to: Float(0.05))
        let sizes = sample.add(StreamVectorComposeNode(context: context, strategy: PortType.Vector3), column: 6, row: 1, named: "Sizes")

        let placements = sample.add(StreamTransformComposeNode(context: context), column: 7, row: 0, named: "Places and Sizes")
        let tileShape = sample.addBox(width: 1.0, height: 1.0, depth: 1.0, column: 7, row: 1, named: "Tile Shape")
        let tileColor = sample.addColorMaterial(simd_float4(0.95, 0.55, 0.2, 1.0), column: 7, row: 2, named: "Tile Color")
        let tiles = sample.add(InstancedMeshNode(context: context), column: 8, row: 0, named: "Tiles")

        sample.connect(widths, "outputStream", to: leftEdges, "inputStream")
        sample.connect(widths, "outputStream", to: halfWidths, "inputA")
        sample.connect(widths, "outputStream", to: total, "inputStream")
        sample.connect(leftEdges, "outputStream", to: middles, "inputA")
        sample.connect(halfWidths, "outputStream", to: middles, "inputB")
        sample.connect(middles, "outputStream", to: middlesOfOne, "inputA")
        sample.connect(total, "outputStream", to: middlesOfOne, "inputB")
        sample.connect(middlesOfOne, "outputStream", to: middlesAcross, "inputA")
        sample.connect(middlesAcross, "outputStream", to: middlesCentered, "inputA")
        sample.connect(middlesCentered, "outputStream", to: places, "inputX")

        sample.connect(widths, "outputStream", to: widthsOfOne, "inputA")
        sample.connect(total, "outputStream", to: widthsOfOne, "inputB")
        sample.connect(widthsOfOne, "outputStream", to: widthsAcross, "inputA")
        sample.connect(widthsAcross, "outputStream", to: sizes, "inputX")
        sample.connect(height, "outputStream", to: sizes, "inputY")
        sample.connect(depth, "outputStream", to: sizes, "inputZ")

        sample.connect(places, "outputStream", to: placements, "inputPositions")
        sample.connect(sizes, "outputStream", to: placements, "inputScales")
        sample.connect(placements, "outputTransforms", to: tiles, "inputTransforms")
        sample.connect(tileShape, "outputGeometry", to: tiles, "inputGeometry")
        sample.connect(tileColor, "outputMaterial", to: tiles, "inputMaterial")

        sample.publishControl(widths, "inputCount", as: "Tile Count")
        sample.publishControl(widths, "inputSeed", as: "Seed")
        sample.publishControl(tileColor, "inputColor", as: "Tile Color")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Uneven Tiles

    Every tile has a random width, yet the row is always full, and always the same length. How does a tile know where to go, when that depends on *all the tiles before it*?

    ### A running total

    Walk along the row adding up widths as you go. Just before each tile, your total is exactly where its **left edge** belongs:

    widths `3, 1, 2` → left edges `0, 3, 4`

    That's **Left Edges** (*Stream Sum*) in **Exclusive** mode: add up everything *before* me, but not me. (*Inclusive* counts me too, and gives right edges.)

    ### Top row: where

    A box grows from its middle, so each place is the left edge plus **half** the width.

    ### Second row: how big

    **Total Width** (*Stream Reduce*) adds up the whole list into a single number. Divide everything by it, and the row becomes exactly 1 long, whatever the widths were. Then we stretch it to 2.4.

    Tiles are stretched a bit less, to **2.0**, and that leaves the gaps.

    > **One value, many tiles.** *Total Width*, *Height* and *Depth* each hold a single value. When a stream is too short, its last value repeats.
    """

    static let tryThis = """
    ### Try this

    1. Change **Seed** and **Tile Count**. The row never overflows.
    2. Set **Left Edges** to *Inclusive*. The tiles slide right, off the end.
    3. Wire **Stream from Array** into the width nodes instead, and type your own widths.
    4. Give every tile its own height too: a second **Stream Random** into *Sizes*, *Y*.
    5. Make a bar chart, a barcode, or a timeline.
    """
}
