import Fabric
import simd

/// A blob and corner detector built from eight small image operations.
/// From the older "4b - Determinant Of Hessians". The Sub Graph version in
/// Iteration, Subgraphs and Environments packs these same nodes into one box.
@MainActor
enum DeterminantOfHessians: SampleLesson
{
    static let fileName = "02 - Determinant of Hessians.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let detector = addDetector(sample, firstColumn: 1)
        let camera = CameraAndImageProcessing.addCamera(sample, column: 0, row: 0)
        let screen = CameraAndImageProcessing.addScreen(sample, column: 8, row: 0)

        sample.connect(camera, "outputTexturePort", to: detector.image, "input")
        sample.connect(detector.result, "outputImage0", to: screen, "inputImage")
        sample.publishControl(detector.reach, "input", as: "Reach (pixels)")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    /// The detector's way in, its knob, and its way out.
    struct Detector
    {
        let image: Node
        let reach: Node
        let result: Node
    }

    /// (Ixx × Iyy) − (Ixy × Ixy), from five edge filters and three blends.
    static func addDetector(_ sample: SampleBuilder, firstColumn: Int, inside subgraph: SubgraphNode? = nil) -> Detector
    {
        let context = sample.context

        let image = sample.add(PassThroughNode<FabricImage>(context: context), column: firstColumn, row: 0, named: "Picture In", inside: subgraph)

        let reach = sample.add(PassThroughNode<Float>(context: context), column: firstColumn, row: 1, named: "Reach", inside: subgraph)
        sample.set(reach, "input", to: Float(4.0))
        let sideways = sample.add(ComposeVectorNode(context: context, strategy: VectorType.float2), column: firstColumn + 1, row: 2, named: "Sideways", inside: subgraph)
        let upAndDown = sample.add(ComposeVectorNode(context: context, strategy: VectorType.float2), column: firstColumn + 1, row: 3, named: "Up and Down", inside: subgraph)
        sample.connect(reach, "output", to: sideways, "inputComponent0")
        sample.connect(reach, "output", to: upAndDown, "inputComponent1")

        func addEdges(_ name: String, along direction: Node, of source: Node, _ sourceKey: String, column: Int, row: Int) -> Node
        {
            let edges = sample.addImageEffect("Effects/Morphology/Sobel.metal", column: firstColumn + column, row: row, named: name, inside: subgraph)
            sample.connect(source, sourceKey, to: edges, "Image")
            sample.connect(direction, "outputVector", to: edges, "Offset")
            return edges
        }

        // Once for the slopes, again for how the slopes change
        let slopeX = addEdges("Slope X", along: sideways, of: image, "output", column: 2, row: 0)
        let slopeY = addEdges("Slope Y", along: upAndDown, of: image, "output", column: 2, row: 1)
        let bendXX = addEdges("Bend XX", along: sideways, of: slopeX, "outputImage0", column: 3, row: 0)
        let bendYY = addEdges("Bend YY", along: upAndDown, of: slopeY, "outputImage0", column: 3, row: 1)
        let bendXY = addEdges("Bend XY", along: upAndDown, of: slopeX, "outputImage0", column: 3, row: 2)

        func addBlend(_ shaderName: String, named name: String, _ first: Node, _ second: Node, column: Int, row: Int) -> Node
        {
            let blend = sample.addImageEffect("EffectsTwoChannel/Mix/\(shaderName).metal", column: firstColumn + column, row: row, named: name, inside: subgraph)
            sample.set(blend, "Amount", to: Float(1.0))
            sample.connect(first, "outputImage0", to: blend, "Image")
            sample.connect(second, "outputImage0", to: blend, "Image 2")
            return blend
        }

        let bothWays = addBlend("Multiply", named: "XX × YY", bendXX, bendYY, column: 4, row: 0)
        let diagonal = addBlend("Multiply", named: "XY × XY", bendXY, bendXY, column: 4, row: 2)
        let result = addBlend("Subtract", named: "Determinant", bothWays, diagonal, column: 5, row: 0)

        return Detector(image: image, reach: reach, result: result)
    }

    static let introduction = """
    # Determinant of Hessians

    A scary name for a simple question: **where in this picture are there spots and corners?** Tracking and photo-stitching software asks it all day.

    ### Build big ideas from small nodes

    There's no "find the corners" node here. We build one from just three kinds of effect:

    1. **Slope X** and **Slope Y** (*Sobel*) find where the picture changes quickly, sideways and up and down. Those are edges.
    2. The three **Bend** nodes run the same filter *again*, on the edges. Now we know how fast the change is changing.
    3. **XX × YY** lights up where the picture bends *both* ways. An edge bends only one way; a spot or a corner bends both.
    4. **XY × XY** is the part caused by slanted edges. **Determinant** subtracts it.

    What's left glows on corners and spots, and stays dark along plain edges.

    ### One knob, many places

    **Reach** says how many pixels apart to compare. It feeds **Sideways** and **Up and Down**, which steer all five filters at once.

    \(CameraAndImageProcessing.cameraHelp)
    """

    static let tryThis = """
    ### Try this

    1. Hold up something with sharp corners, like a book or a checkerboard.
    2. Change **Reach**. Small finds fine detail; large finds bigger shapes.
    3. Wire **Slope X**, then **Bend XX**, then **XX × YY** straight into **Screen** to see each step on its own.
    4. Too dark? Add a **Levels** before **Screen** and lower its *Input Max*.
    5. Lots of wires? Topic 5 packs this same graph into one tidy node.
    """
}
