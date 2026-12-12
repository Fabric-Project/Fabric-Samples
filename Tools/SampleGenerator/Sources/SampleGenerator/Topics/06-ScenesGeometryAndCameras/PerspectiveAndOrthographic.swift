import Fabric
import simd

/// The same row of boxes through both cameras, side by side. A graph draws with
/// one camera, so each view is its own Render to Image.
@MainActor
enum PerspectiveAndOrthographic: SampleLesson
{
    static let fileName = "05 - Perspective and Orthographic Cameras.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let cameraPosition = sample.add(PassThroughNode<simd_float3>(context: context), column: 0, row: 0, named: "Camera Position")
        sample.set(cameraPosition, "input", to: simd_float3(2.5, 2.0, 4.0))

        let views: [(name: String, camera: Node, across: Float)] = [
            ("Perspective", PerspectiveCameraNode(context: context), -0.65),
            ("Orthographic", OrthographicCameraNode(context: context), 0.65),
        ]

        for (row, view) in views.enumerated()
        {
            let picture = sample.add(DeferredSubgraphNode(context: context), column: 1, row: row, named: "\(view.name) View")
            sample.set(picture, "inputWidth", to: 1000)
            sample.set(picture, "inputHeight", to: 1000)

            let cameraInlet = addBoxes(sample, seenBy: view.camera, named: "\(view.name) Camera", inside: picture)
            sample.connect(sample.port(cameraPosition, "output"), to: cameraInlet)

            let panel = sample.addRegisteredNode(listedAs: "Image Mesh", column: 2, row: row, named: "\(view.name) Panel")
            sample.set(panel, "inputSize", to: Float(1.2))
            sample.set(panel, "inputPosition", to: simd_float3(view.across, 0.0, 0.0))
            sample.connect(picture, "outputColorTexture", to: panel, "inputImage")
        }

        sample.publishControl(cameraPosition, "input", as: "Camera Position")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    /// Five boxes going away from the camera. Returns the Sub Graph's Camera Position inlet.
    static func addBoxes(_ sample: SampleBuilder, seenBy camera: Node, named cameraName: String, inside subgraph: SubgraphNode) -> Fabric.Port
    {
        let context = sample.context
        let boxCount = 5

        let position = sample.add(PassThroughNode<simd_float3>(context: context), column: 0, row: 0, named: "Position", inside: subgraph)
        let aim = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.target), column: 1, row: 0, named: "Look at the Middle", inside: subgraph)
        sample.set(aim, "inputTarget", to: simd_float3.zero)
        sample.add(camera, column: 2, row: 0, named: cameraName, inside: subgraph)

        let light = sample.add(DirectionalLightNode(context: context), column: 2, row: 1, named: "Light", inside: subgraph)
        sample.set(light, "inputPosition", to: simd_float3(2.0, 5.0, 3.0))
        sample.set(light, "inputIntensity", to: Float(2.5))

        let boxShape = sample.addBox(width: 0.3, height: 0.3, depth: 0.3, column: 0, row: 2, named: "Box Shape", inside: subgraph)
        let boxLook = sample.addPhysicalMaterial(simd_float4(1.0, 0.55, 0.15, 1.0), roughness: 0.6, column: 1, row: 2, named: "Orange", inside: subgraph)

        for boxIndex in 0..<boxCount
        {
            let depth = Float(boxIndex - boxCount / 2) * 0.6
            sample.addMesh(boxShape, boxLook, column: 2, row: 2 + boxIndex, named: "Box \(boxIndex + 1)", at: simd_float3(0.0, 0.0, depth), inside: subgraph)
        }

        sample.connect(position, "output", to: aim, "inputPosition")
        sample.connect(position, "output", to: camera, "inputPosition")
        sample.connect(aim, "outputOrientation", to: camera, "inputOrientation")

        return sample.publish(position, "input", as: "Camera Position", from: subgraph)
    }

    static let introduction = """
    # Perspective and Orthographic Cameras

    Both pictures show the **same five boxes** from the **same spot**. Only the camera is different.

    ### Perspective (left)

    Far things look smaller, and lines that run side by side seem to meet in the distance. It's how eyes and lenses see. Use it for anything that should feel like a place.

    ### Orthographic (right)

    Size never changes with distance. The nearest and farthest box are drawn exactly the same size, and parallel lines stay parallel. Use it for maps, diagrams, isometric art, interfaces, and 2D work where you want sizes to mean something.

    ### Why two boxes of nodes?

    A graph draws with **one camera**. To show two, each view is a **Render To Image and Depth**: a Sub Graph that draws into a picture instead of the screen. We then hang each picture on an **Image Mesh**.

    Double-click either one to look inside.
    """

    static let tryThis = """
    ### Try this

    1. Set **Camera Position** to *(2.5, 2, 12)*. On the left the boxes shrink away. On the right nothing gets smaller.
    2. Look straight down the row with *(0, 0, 4)*. On the right, the first box hides all the others.
    3. Step inside **Orthographic View** and change the camera's *Scale* to *(2, 2, 2)*. That's how you zoom out with this camera.
    """
}
