import Fabric
import simd

/// One small picture shown twice: stretched, and upscaled.
@MainActor
enum Upscaling: SampleLesson
{
    static let fileName = "03 - Upscaling.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let picture = sample.add(DeferredSubgraphNode(context: context), column: 0, row: 0, named: "Small Picture")
        sample.set(picture, "inputWidth", to: 128)
        sample.set(picture, "inputHeight", to: 128)
        addFineDetail(sample, inside: picture)

        let twice = sample.addRegisteredNode(listedAs: "Upsample", column: 1, row: 1, named: "Twice as Big")
        let fourTimes = sample.addRegisteredNode(listedAs: "Upsample", column: 2, row: 1, named: "Four Times as Big")
        sample.connect(picture, "outputColorTexture", to: twice, "Image")
        sample.connect(twice, "outputImage0", to: fourTimes, "Image")

        let white = sample.addColorMaterial(SampleColors.white, column: 3, row: 2, named: "White")
        let sides: [(name: String, source: Node, outlet: String, across: Float)] = [
            ("Just Stretched", picture, "outputColorTexture", -0.87),
            ("Upscaled", fourTimes, "outputImage0", 0.87),
        ]
        for (row, side) in sides.enumerated()
        {
            let screen = CameraAndImageProcessing.addScreen(sample, column: 3, row: row)
            sample.set(screen, "inputScale", to: simd_float3(0.84, 0.84, 1.0))
            sample.set(screen, "inputPosition", to: simd_float3(side.across, 0.1, 0.0))
            sample.connect(side.source, side.outlet, to: screen, "inputImage")
            sample.addText(side.name, look: white, height: 0.13, at: simd_float3(side.across, -0.87, 0.0), column: 4, row: row, named: "\(side.name) Label")
        }

        sample.publishControl(picture, "inputWidth", as: "Width in Pixels")
        sample.publishControl(picture, "inputHeight", as: "Height in Pixels")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)
        sample.note(insideNote, .above, inside: picture)

        return sample
    }

    /// Thin, slowly turning things: exactly what a small picture is bad at.
    private static func addFineDetail(_ sample: SampleBuilder, inside picture: SubgraphNode)
    {
        let context = sample.context

        let spin = sample.addClock(rate: 10.0, column: 0, row: 0, named: "Spin", inside: picture)
        let colors = [SampleColors.blue, SampleColors.green, SampleColors.yellow, SampleColors.orange, SampleColors.pink]
        for (index, color) in colors.enumerated()
        {
            let stick = sample.addBox(width: 1.7 - Float(index) * 0.1, height: 0.02 + Float(index) * 0.006, depth: 0.01, column: 2, row: index, named: "Stick \(index + 1) Shape", inside: picture)
            let look = sample.addColorMaterial(color, column: 3, row: index, named: "Color \(index + 1)", inside: picture)
            let angle = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 1, row: index + 1, named: "Stick \(index + 1) Turn", inside: picture)
            let offset = sample.addMathExpression("spin + \(index * 36)", column: 0, row: index + 1, named: "Stick \(index + 1) Angle", inside: picture)
            sample.connect(spin, "outputNumber", to: offset, "spin")
            sample.connect(offset, "result", to: angle, "inputZ")
            let mesh = sample.addMesh(stick, look, column: 4, row: index, named: "Stick \(index + 1)", inside: picture)
            sample.connect(angle, "outputOrientation", to: mesh, "inputOrientation")
        }
    }

    static let introduction = """
    # Upscaling

    Both sides show the **same** picture, and it's tiny: 128 pixels across.

    - **Just Stretched**: shown as it is. The edges go soft and jagged.
    - **Upscaled**: made bigger by two **Upsample** nodes, each doubling it. 128 → 256 → 512. The edges come back crisp.

    ### Why not draw it big?

    Twice as wide *and* twice as tall is **four times** as many pixels to work out. A heavy scene might not keep up. Draw it small, then upscale, and you get most of the quality for a fraction of the work. Games do this all the time.

    ### It can't invent

    Upscaling looks at the edges that are there, and sharpens them. It can't bring back anything the small picture never had. If a line was too thin to draw, it stays gone.
    """

    static let tryThis = """
    ### Try this

    1. Set both **Width** and **Height** to **64**, then to **480**. When can't you tell the sides apart?
    2. Take out **Four Times as Big**. Is one doubling enough?
    3. Use it last. Do blurs and other effects on the small picture first, where they're cheap.
    """

    static let insideNote = """
    ### Inside Small Picture

    Five thin, turning sticks. Thin slanted lines are the hardest thing for a small picture.
    """
}
