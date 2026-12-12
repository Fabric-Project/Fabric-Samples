import Fabric
import simd

/// A floor, four objects, one light and a camera that keeps its eye on the ring.
/// From the older "3a - 3D Scene". Render to Image draws the same scene off screen.
@MainActor
enum ThreeDimensionalScene: SampleLesson
{
    static let fileName = "04 - 3D Scene.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let scene = addScene(sample)

        sample.publishControl(scene.cameraPosition, "input", as: "Camera Position")
        sample.publishControl(scene.light, "inputPosition", as: "Light Position")
        sample.publishControl(scene.light, "inputShadowStrength", as: "Shadow Strength")
        sample.publishControl(scene.sideToSide, "inputPeriod", as: "Ring Period (secs)")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    /// The scene's nodes a sample may publish.
    struct Scene
    {
        let cameraPosition: Node
        let light: Node
        let sideToSide: Node
    }

    /// The whole scene, at the top level or inside a Sub Graph.
    static func addScene(_ sample: SampleBuilder, inside subgraph: SubgraphNode? = nil) -> Scene
    {
        let context = sample.context

        // The ring slides side to side
        let sideToSide = sample.add(NumberLFONode(context: context), column: 0, row: 0, named: "Side to Side", inside: subgraph)
        sample.set(sideToSide, "inputPeriod", to: Float(6.0))
        let across = sample.add(NumberRemapNode(context: context), column: 1, row: 0, named: "0–1 to Across", inside: subgraph)
        sample.set(across, "inputNewMinNumber", to: Float(-1.2))
        sample.set(across, "inputNewMaxNumber", to: Float(1.2))
        let ringSpot = sample.add(ComposeVectorNode(context: context, strategy: VectorType.float3), column: 2, row: 0, named: "Ring Spot", inside: subgraph)
        sample.set(ringSpot, "inputComponent2", to: Float(1.0))

        // The camera sits still and turns to watch the ring
        let cameraPosition = sample.add(PassThroughNode<simd_float3>(context: context), column: 2, row: 1, named: "Camera Position", inside: subgraph)
        sample.set(cameraPosition, "input", to: simd_float3(3.0, 1.0, 5.0))
        let cameraAim = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.target), column: 3, row: 1, named: "Look at the Ring", inside: subgraph)
        let camera = sample.add(PerspectiveCameraNode(context: context), column: 5, row: 0, named: "Camera", inside: subgraph)

        let light = sample.add(DirectionalLightNode(context: context), column: 5, row: 1, named: "Sunlight", inside: subgraph)
        sample.set(light, "inputPosition", to: simd_float3(0.1, 3.0, 6.0))
        sample.set(light, "inputIntensity", to: Float(2.2))
        sample.set(light, "inputShadowStrength", to: Float(0.87))
        sample.set(light, "inputShadowRadius", to: Float(3.0))

        let ringGeometry = sample.addRing(radius: 0.35, tubeRadius: 0.1, column: 3, row: 2, named: "Ring Shape", inside: subgraph)
        let ringLook = sample.addPhysicalMaterial(simd_float4(0.04, 0.32, 1.0, 1.0), roughness: 0.36, metallic: 0.64, column: 4, row: 2, named: "Polished Blue", inside: subgraph)
        let ring = sample.addMesh(ringGeometry, ringLook, column: 5, row: 2, named: "Ring", inside: subgraph)

        let floorGeometry = sample.add(PlaneGeometryNode(context: context), column: 3, row: 3, named: "Floor Shape", inside: subgraph)
        sample.set(floorGeometry, "inputPlane", to: "ZX")
        sample.set(floorGeometry, "inputWidth", to: Float(10.0))
        sample.set(floorGeometry, "inputHeight", to: Float(10.0))
        let floorLook = sample.add(BasicDiffuseMaterialNode(context: context), column: 4, row: 3, named: "Matte Grey", inside: subgraph)
        sample.set(floorLook, "inputColor", to: simd_float4(0.21, 0.21, 0.21, 1.0))
        let floor = sample.addMesh(floorGeometry, floorLook, column: 5, row: 3, named: "Floor", at: simd_float3(0.0, -1.0, 0.0), inside: subgraph)
        sample.set(floor, "inputDoubleSided", to: true)
        sample.set(floor, "inputCullingMode", to: "None")

        let boxGeometry = sample.addBox(width: 0.75, height: 0.75, depth: 0.75, column: 3, row: 4, named: "Box Shape", inside: subgraph)
        let boxLook = sample.add(BasicDiffuseMaterialNode(context: context), column: 4, row: 4, named: "Matte Red", inside: subgraph)
        sample.set(boxLook, "inputColor", to: simd_float4(1.0, 0.06, 0.18, 1.0))
        sample.addMesh(boxGeometry, boxLook, column: 5, row: 4, named: "Box", at: simd_float3(0.75, -0.6, -1.0), inside: subgraph)

        let coneGeometry = sample.add(ConeGeometryNode(context: context), column: 3, row: 5, named: "Cone Shape", inside: subgraph)
        sample.set(coneGeometry, "inputRadius", to: Float(0.5))
        sample.set(coneGeometry, "inputHeight", to: Float(1.0))
        let coneLook = sample.add(BasicDiffuseMaterialNode(context: context), column: 4, row: 5, named: "See-Through Green", inside: subgraph)
        sample.set(coneLook, "inputColor", to: simd_float4(0.0, 1.0, 0.2, 0.35))
        sample.set(coneLook, "inputBlending", to: "Alpha")
        sample.addMesh(coneGeometry, coneLook, column: 5, row: 5, named: "Cone", at: simd_float3(-1.0, -0.45, -0.75), inside: subgraph)

        let wordsGeometry = sample.add(ExtrudedTextGeometryNode(context: context), column: 3, row: 6, named: "Words Shape", inside: subgraph)
        sample.set(wordsGeometry, "inputText", to: "Shadows")
        sample.set(wordsGeometry, "inputFont", to: "Helvetica Neue")
        let wordsLook = sample.addPhysicalMaterial(simd_float4(1.0, 0.16, 0.7, 1.0), roughness: 0.6, column: 4, row: 6, named: "Pink", inside: subgraph)
        let words = sample.addMesh(wordsGeometry, wordsLook, column: 5, row: 6, named: "Words", at: simd_float3(0.0, -0.4, 0.2), inside: subgraph)
        sample.set(words, "inputScale", to: simd_float3(0.5, 0.5, 0.1))

        sample.connect(sideToSide, "outputValue", to: across, "inputNumber")
        sample.connect(across, "outputNumber", to: ringSpot, "inputComponent0")
        sample.connect(ringSpot, "outputVector", to: ring, "inputPosition")
        sample.connect(ringSpot, "outputVector", to: cameraAim, "inputTarget")
        sample.connect(cameraPosition, "output", to: cameraAim, "inputPosition")
        sample.connect(cameraPosition, "output", to: camera, "inputPosition")
        sample.connect(cameraAim, "outputOrientation", to: camera, "inputOrientation")

        return Scene(cameraPosition: cameraPosition, light: light, sideToSide: sideToSide)
    }

    static let introduction = """
    # 3D Scene

    So far everything has faced us flat. A scene needs two more things: somewhere to **look from**, and some **light**.

    ### The camera

    Without a camera, Fabric uses one that looks straight at the middle. Add a **Perspective Camera** and it takes over. *Perspective* means far things look smaller, as your eyes see them.

    This camera stays at **Camera Position** and turns to watch the ring. **Look at the Ring** works out that turn. The *Orientation* topic covers that trick and many like it.

    ### The light

    **Sunlight** is a *Directional Light*: like the sun, all its rays travel the same way. Where you put it only sets the direction. It casts the shadows you see on the floor.

    ### Surfaces react differently

    - **Matte Grey** and **Matte Red** are *Diffuse*: light spreads evenly. Cheap and simple.
    - **Polished Blue** and **Pink** are *Physical*: they have roughness and metal, so they catch highlights.
    - **See-Through Green** is Diffuse with *Blending Mode* set to **Alpha** and a low alpha, so you see through it.
    """

    static let tryThis = """
    ### Try this

    1. Change **Camera Position**. Try *(0, 6, 0.1)* to look straight down. It keeps watching the ring.
    2. Move **Light Position** left and right, and watch the shadows swing the other way.
    3. Set **Shadow Strength** to **0**. Everything seems to float: shadows are what glue objects to the ground.
    4. Wire **0–1 to Across** into the light's position to animate it. You'll need a *Vector Compose*.
    """
}
