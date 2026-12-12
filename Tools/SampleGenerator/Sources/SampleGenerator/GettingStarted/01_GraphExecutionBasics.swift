import Fabric
import simd

/// Lesson 01: what a node is, how Fabric pulls from the screen backwards, draw
/// order between two overlapping objects, and published controls.
@MainActor
enum GraphExecutionBasics: SampleLesson
{
    static let fileName = "01 - Graph Execution Basics.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        // Lane 1: the planet. Shape, look, then the Mesh that shows them.
        let sphereGeometry = sample.add(SphereGeometryNode(context: context), column: 0, row: 0)
        sample.set(sphereGeometry, "inputRadius", to: Float(0.5))

        let planetMaterial = sample.add(BasicDiffuseMaterialNode(context: context), column: 1, row: 0, named: "Planet Look")
        sample.set(planetMaterial, "inputColor", to: simd_float4(1.0, 0.55, 0.2, 1.0))

        let planet = sample.add(MeshNode(context: context), column: 2, row: 0, named: "Planet")
        sample.set(planet, "inputRenderOrder", to: 1)

        // Lane 2: the welcome sign. Text is just another shape.
        let textGeometry = sample.add(TesselatedTextGeometryNode(context: context), column: 0, row: 1, named: "Welcome Text")
        sample.set(textGeometry, "inputText", to: "Welcome!")

        let signMaterial = sample.add(BasicColorMaterialNode(context: context), column: 1, row: 1, named: "Sign Look")
        sample.set(signMaterial, "inputColor", to: simd_float4(0.25, 0.6, 1.0, 1.0))
        // With depth testing off, the sign ignores 3D depth and draws in Render Order.
        sample.set(signMaterial, "inputDepthTest", to: false)
        sample.set(signMaterial, "inputWriteDepth", to: false)

        // Text is made 1 unit tall, so the sign is scaled down to fit across the planet.
        let sign = sample.add(MeshNode(context: context), column: 2, row: 1, named: "Sign")
        sample.set(sign, "inputPosition", to: simd_float3(0.0, -0.3, 0.0))
        sample.set(sign, "inputScale", to: simd_float3(repeating: 0.22))
        sample.set(sign, "inputRenderOrder", to: 2)

        // The light and the camera
        let light = sample.add(DirectionalLightNode(context: context), column: 3, row: 0, named: "Sun Light")
        sample.set(light, "inputPosition", to: simd_float3(2.0, 3.0, 4.0))

        sample.add(PerspectiveCameraNode(context: context), column: 3, row: 1, named: "Camera")

        sample.connect(sphereGeometry, "outputGeometry", to: planet, "inputGeometry")
        sample.connect(planetMaterial, "outputMaterial", to: planet, "inputMaterial")
        sample.connect(textGeometry, "outputGeometry", to: sign, "inputGeometry")
        sample.connect(signMaterial, "outputMaterial", to: sign, "inputMaterial")

        // The controls worth playing with, always in the Inspector
        sample.publishControl(sphereGeometry, "inputRadius", as: "Planet Size")
        sample.publishControl(planetMaterial, "inputColor", as: "Planet Color")
        sample.publishControl(textGeometry, "inputText", as: "Sign Text")
        sample.publishControl(sign, "inputRenderOrder", as: "Sign Render Order")

        sample.note(introduction, .left)
        sample.note(publishedControls, .right)
        sample.note(tryThis, .right)
        sample.note(cameraAndLight, .below)

        return sample
    }

    static let introduction = """
    # 01 · How a Graph Runs

    Welcome! This is about the smallest scene that puts something on screen. Let's read it together.

    ### Boxes and wires

    Each box is a **node**. A node does one small job.

    Wires carry things from the **right side** of one node (its *outputs*) to the **left side** of another (its *inputs*).

    ### Fabric works backwards from the screen

    Fabric starts with the nodes that *show* something, asks them "what do you need?", and follows their wires backwards.

    - **Showers** put things on screen: *Mesh*, *Light* and *Camera*. Fabric calls them **Consumers**.
    - **Makers** create something from nothing: *Sphere Geometry*, *2D Text Geometry*. Fabric calls them **Providers**.
    - **Changers** take something in and pass a new version on: *Diffuse Material*, *Color Material*. Fabric calls them **Processors**.

    If a node isn't wired, directly or through other nodes, into a Shower, **it doesn't run at all**. Fabric never does work nobody asked for.

    ### A Mesh is a shape plus a look

    Each row of this graph builds one thing, left to right:

    - **Geometry** is the shape.
    - **Material** is the surface: its color, its shine, how it reacts to light.
    - A **Mesh** joins the two and draws them.

    One Material can feed many Meshes, and so can one Geometry.

    There's no "Renderer" node to add: the Fabric output window is the renderer.
    """

    static let publishedControls = """
    ### Your control panel

    Open the **Inspector** (the right sidebar). At the top, under **Published**, you'll find four controls: *Planet Size*, *Planet Color*, *Sign Text* and *Sign Render Order*.

    They're always there, whatever you've clicked on. Each one is an input of a node in this graph that has been **published**: picked out and given a friendly name.

    Every lesson publishes the inputs worth playing with, so you can start there.

    **Publish your own:** right-click any input dot that has no wire and choose **Publish**. Choose **Rename…** from the same menu to give it a name.
    """

    static let tryThis = """
    ### Try this

    1. Drag **Planet Size** in the Inspector. The sphere grows and shrinks.
    2. Drag the wire off **Planet**'s *Geometry* input. The planet vanishes: nobody is asking for the sphere any more. Plug it back in.
    3. Type your own name into **Sign Text**. Text is just another shape.
    4. Set **Sign Render Order** to **0**. The sign slips *behind* the planet. Set it back to **2** to bring it in front. Bigger numbers draw later, and later means on top.
    5. Why does that work? The sign's material has **Depth Test** switched off, so it ignores who is nearer in 3D and paints in the order it's told. Switch Depth Test on in **Sign Look** and 3D position decides instead.
    """

    static let cameraAndLight = """
    ### Camera and light

    The **Camera** is where you look from. Delete it and Fabric quietly uses a built-in camera in the same spot. In this starting view the screen is **2 units tall**: the top edge is at 1, the bottom edge at -1, and the middle is 0.

    The **Sun Light** lights the planet. Delete it and the planet turns black, because *Diffuse* materials need light to be seen. The sign doesn't care: *Color Material* ignores light.
    """
}
