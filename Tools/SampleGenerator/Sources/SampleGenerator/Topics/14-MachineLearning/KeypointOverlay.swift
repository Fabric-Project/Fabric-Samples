import Fabric
import simd

/// What the face and hand samples share: tracked points, drawn as dots over the camera.
@MainActor
enum KeypointOverlay
{
    /// Joins `pointArrays` into one array, turns 2D into 3D, and draws a dot at
    /// each. Uses six columns from `firstColumn`, and a row per array.
    static func addDots(_ sample: SampleBuilder, from source: Node, pointArrays: [String], radius: Float, firstColumn: Int)
    {
        let context = sample.context

        // A + B, then + C, then + D...
        var joined = sample.port(source, pointArrays[0])
        for (row, pointArray) in pointArrays.dropFirst().enumerated()
        {
            let append = sample.add(ArrayAppendNode(context: context, portType: .Vector2), column: firstColumn, row: row, named: "Add \(sample.port(source, pointArray).name)")
            sample.connect(joined, to: sample.port(append, "inputArrayA"))
            sample.connect(source, pointArray, to: append, "inputArrayB")
            joined = sample.port(append, "outputPort")
        }

        let apart = sample.add(DecomposeVectorArrayNode(context: context, strategy: VectorType.float2), column: firstColumn + 1, row: 0, named: "All X, All Y")
        let threeDimensional = sample.add(ComposeVectorArrayNode(context: context, strategy: VectorType.float3), column: firstColumn + 2, row: 0, named: "Back Together in 3D")
        let placements = sample.add(ComposeTransformArrayNode(context: context, strategy: TransformCompositionMode.trs), column: firstColumn + 3, row: 0, named: "Points to Placements")
        let onTheGPU = sample.add(ArrayToStreamNode(context: context, strategy: PortType.Transform), column: firstColumn + 4, row: 0, named: "To the Graphics Card")

        let dotShape = sample.add(CircleGeometryNode(context: context), column: firstColumn + 4, row: 1, named: "Dot Shape")
        sample.set(dotShape, "inputSize", to: radius)
        let dotColor = sample.addColorMaterial(simd_float4(1.0, 0.9, 0.3, 1.0), column: firstColumn + 4, row: 2, named: "Dot Color")
        sample.set(dotColor, "inputDepthTest", to: false)
        // The backdrop blends with Alpha, so it's drawn after anything opaque and would cover the dots.
        sample.set(dotColor, "inputBlending", to: "Alpha")

        let dots = sample.add(InstancedMeshNode(context: context), column: firstColumn + 5, row: 0, named: "Dots")
        sample.set(dots, "inputCastsShadow", to: false)
        sample.set(dots, "inputRenderOrder", to: 1)

        sample.connect(joined, to: sample.port(apart, "inputArray"))
        sample.connect(apart, "outputComponent0", to: threeDimensional, "inputComponent0")
        sample.connect(apart, "outputComponent1", to: threeDimensional, "inputComponent1")
        sample.connect(threeDimensional, "outputArray", to: placements, "inputPositions")
        sample.connect(placements, "outputTransforms", to: onTheGPU, "inputArray")
        sample.connect(onTheGPU, "outputStream", to: dots, "inputTransforms")
        sample.connect(dotShape, "outputGeometry", to: dots, "inputGeometry")
        sample.connect(dotColor, "outputMaterial", to: dots, "inputMaterial")

        sample.publishControl(dotShape, "inputSize", as: "Dot Size")
        sample.publishControl(dotColor, "inputColor", as: "Dot Color")
    }

    /// The camera's picture behind the dots. Tracked points are in units where the
    /// picture is 2 wide, so this screen is sized by its width.
    static func addBackdrop(_ sample: SampleBuilder, column: Int, row: Int) -> Node
    {
        let backdrop = sample.addRegisteredNode(listedAs: "Image Mesh", column: column, row: row, named: "Backdrop")
        sample.set(backdrop, "inputSize", to: Float(2.0))
        sample.set(backdrop, "inputWriteDepth", to: false)
        return backdrop
    }

    /// How an array of 2D points becomes dots.
    static let pipelineNote = """
    ### From points to dots

    1. The **Add** nodes join every list into one long list. We draw all points the same way, so they can travel together.
    2. Tracking gives flat, 2D points, and Fabric draws in 3D. **All X, All Y** splits them, and **Back Together in 3D** rebuilds them with three numbers. Its *Z* is left unwired, so it's 0.
    3. **Points to Placements** turns each position into a placement.
    4. **To the Graphics Card** copies the list over, and **Dots** (*Instanced Mesh*) draws one circle at each, all in one go.
    """
}
