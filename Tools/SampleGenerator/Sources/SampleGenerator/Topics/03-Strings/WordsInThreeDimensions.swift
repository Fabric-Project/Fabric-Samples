import Fabric
import simd

/// The same word flat and solid, so the difference shows as they turn.
@MainActor
enum WordsInThreeDimensions: SampleLesson
{
    static let fileName = "04 - Words in 2D and 3D.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let word = sample.add(PassThroughNode<String>(context: context), column: 0, row: 0, named: "Word")
        sample.set(word, "input", to: "Fabric")

        let sway = sample.add(NumberLFONode(context: context), column: 0, row: 1, named: "Sway")
        sample.set(sway, "inputPeriod", to: Float(6.0))
        let angle = sample.add(NumberRemapNode(context: context), column: 1, row: 1, named: "0–1 to Degrees")
        sample.set(angle, "inputNewMinNumber", to: Float(-55.0))
        sample.set(angle, "inputNewMaxNumber", to: Float(55.0))
        let turn = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 2, row: 1, named: "Turn")

        let flatShape = sample.add(TesselatedTextGeometryNode(context: context), column: 1, row: 0, named: "Flat Word")
        sample.set(flatShape, "inputFont", to: "Arial Rounded MT Bold")
        let flatLook = sample.addPhysicalMaterial(SampleColors.blue, roughness: 0.4, column: 2, row: 0, named: "Flat Look")
        let flat = sample.addMesh(flatShape, flatLook, column: 3, row: 0, named: "2D", at: simd_float3(0.0, 0.36, 0.0))
        sample.set(flat, "inputDoubleSided", to: true)
        sample.set(flat, "inputCullingMode", to: "None")

        let solidShape = sample.add(ExtrudedTextGeometryNode(context: context), column: 1, row: 2, named: "Solid Word")
        sample.set(solidShape, "inputFont", to: "Arial Rounded MT Bold")
        let solidLook = sample.addPhysicalMaterial(SampleColors.orange, roughness: 0.4, column: 2, row: 2, named: "Solid Look")
        let solid = sample.addMesh(solidShape, solidLook, column: 3, row: 2, named: "3D", at: simd_float3(0.0, -0.4, 0.0))

        // Letters are made one unit deep. A third of that reads better.
        for (mesh, depth) in [(flat, Float(0.6)), (solid, Float(0.2))]
        {
            sample.set(mesh, "inputScale", to: simd_float3(0.52, 0.52, depth))
            sample.connect(turn, "outputOrientation", to: mesh, "inputOrientation")
        }

        let keyLight = sample.add(DirectionalLightNode(context: context), column: 3, row: 3, named: "Key Light")
        sample.set(keyLight, "inputPosition", to: simd_float3(2.0, 2.0, 4.0))
        sample.set(keyLight, "inputIntensity", to: Float(2.5))
        let sideLight = sample.add(DirectionalLightNode(context: context), column: 3, row: 4, named: "Side Light")
        sample.set(sideLight, "inputPosition", to: simd_float3(-5.0, 1.0, 1.0))
        sample.set(sideLight, "inputColor", to: simd_float3(0.5, 0.65, 1.0))
        sample.set(sideLight, "inputIntensity", to: Float(1.5))
        for light in [keyLight, sideLight]
        {
            sample.set(light, "inputShadowStrength", to: Float(0.0))
        }

        sample.connect(word, "output", to: flatShape, "inputText")
        sample.connect(word, "output", to: solidShape, "inputText")
        sample.connect(sway, "outputValue", to: angle, "inputNumber")
        sample.connect(angle, "outputNumber", to: turn, "inputY")

        sample.publishControl(word, "input", as: "Word")
        sample.publishControl(flatShape, "inputFont", as: "2D Font")
        sample.publishControl(solidShape, "inputFont", as: "3D Font")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Words in 2D and 3D

    To draw words, turn them into a **shape** first. Then they're like any other shape: give them a Material and a Mesh.

    - **2D Text Geometry** makes flat letters, like a paper cut-out. Turn it sideways and it disappears.
    - **3D Text Geometry** makes solid letters, with sides. It catches the light as it turns.

    ### Which one?

    Titles, labels and anything that faces the viewer: **2D**. It's less work to draw. Signs, logos and things that tumble: **3D**.

    ### Size and depth

    A line of text is **1 unit** tall, and 3D letters are **1 unit** deep. That's very deep! Use the Mesh's **Scale** to fix it: X and Y set the size, and **Z** sets the depth.

    ### Where's the middle?

    Words are centered on their position, so a longer word grows both ways.
    """

    static let tryThis = """
    ### Try this

    1. Change **Word** and pick some fonts. Fonts come from your Mac, so a document you send to a friend may look different there.
    2. Click **3D** and set its *Scale* Z to **1**, then to **0.02**.
    3. Give **3D** a *Metallic* of 1 and put it inside a *Skybox Subgraph Node*, as *Image Based Lighting* does.
    4. Every word is a Geometry, so anything that takes a Geometry takes words. See *Dancing Letters*, and *Words into Dust* in the particles topic.
    """
}
