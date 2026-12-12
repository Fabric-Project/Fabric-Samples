import Fabric
import simd

/// Lesson 09: streams, the GPU's lists. Sixteen thousand points, every one
/// pushed around by animated noise, tumbled by a second noise, and drawn as a
/// shiny pyramid, every frame, without a single per-item node. The GPU does
/// the same small job to every item at once.
@MainActor
enum StreamsAndInstances: SampleLesson
{
    static let fileName = "09 - Streams and Instances.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        // Row 0: points → positions → plus noise → placements → one pyramid at every placement
        let grid = sample.add(PointsGridNode(context: context), column: 0, row: 0, named: "Grid of Spots")
        sample.set(grid, "inputColumns", to: 160)
        sample.set(grid, "inputRows", to: 100)
        sample.set(grid, "inputColumnSpacing", to: Float(0.018))
        sample.set(grid, "inputRowSpacing", to: Float(0.018))

        let spots = sample.add(DecomposePointsNode(context: context), column: 1, row: 0, named: "Just the Positions")

        let wobble = sample.add(StreamNoiseNode(context: context, strategy: PortType.Vector3), column: 2, row: 0, named: "Wobble")
        sample.set(wobble, "inputFrequency", to: Float(1.5))
        sample.set(wobble, "inputAmplitude", to: Float(0.15))
        sample.set(wobble, "inputCurl", to: true)

        let wobbledSpots = sample.add(StreamMathNode(context: context, sources: ["b": .stream], initialStrategy: PortType.Vector3.rawValue), column: 3, row: 0, named: "Spots + Wobble")

        let placements = sample.add(StreamTransformComposeNode(context: context), column: 5, row: 0, named: "Spots to Placements")

        // Four sides around a point: a pyramid
        let pyramidGeometry = sample.add(ConeGeometryNode(context: context), column: 6, row: 1, named: "Pyramid")
        sample.set(pyramidGeometry, "inputRadius", to: Float(0.011))
        sample.set(pyramidGeometry, "inputHeight", to: Float(0.02))
        sample.set(pyramidGeometry, "inputAngularResolution", to: 4)
        sample.set(pyramidGeometry, "inputRadialResolution", to: 1)
        sample.set(pyramidGeometry, "inputVerticalResolution", to: 1)

        let pyramidLook = sample.add(StandardMaterialNode(context: context), column: 6, row: 2, named: "Shiny Look")
        sample.set(pyramidLook, "inputBaseColor", to: simd_float4(0.85, 0.9, 1.0, 1.0))
        sample.set(pyramidLook, "inputMetallic", to: Float(0.8))
        sample.set(pyramidLook, "inputRoughness", to: Float(0.3))

        let pyramids = sample.add(InstancedMeshNode(context: context), column: 7, row: 0, named: "16,000 Pyramids")

        // Row 1: a second noise turns each pyramid in place.
        // A rotation needs 4 numbers, so the noise's X, Y and Z are split out and rebuilt as 4 (W left at 0).
        let tumble = sample.add(StreamNoiseNode(context: context, strategy: PortType.Vector3), column: 2, row: 1, named: "Tumble")
        sample.set(tumble, "inputFrequency", to: Float(2.0))
        sample.set(tumble, "inputCurl", to: false)

        let tumbleApart = sample.add(StreamVectorDecomposeNode(context: context, strategy: PortType.Vector3), column: 3, row: 1, named: "Tumble X Y Z")
        let tumbleRotations = sample.add(StreamVectorComposeNode(context: context, strategy: PortType.Vector4), column: 4, row: 1, named: "Tumble to Rotations")

        // Row 2: the noise's own clock. An Integral adds Speed a little every frame,
        // so changing Speed changes the pace without the field jumping.
        let wobbleClock = sample.add(NumberIntegralNode(context: context), column: 1, row: 2, named: "Wobble Clock")
        sample.set(wobbleClock, "inputNumber", to: Float(0.3))

        // Two colored lights, either side, so the metal catches color as it turns
        let coolLight = sample.add(PointLightNode(context: context), column: 7, row: 1, named: "Cool Light")
        sample.set(coolLight, "inputPosition", to: simd_float3(-1.2, 0.8, 1.2))
        sample.set(coolLight, "inputColor", to: simd_float3(0.3, 0.7, 1.0))
        sample.set(coolLight, "inputIntensity", to: Float(8.0))
        sample.set(coolLight, "inputRadius", to: Float(100.0))
        sample.set(coolLight, "inputShadowStrength", to: Float(0.0))

        let warmLight = sample.add(PointLightNode(context: context), column: 7, row: 2, named: "Warm Light")
        sample.set(warmLight, "inputPosition", to: simd_float3(1.2, -0.6, 1.2))
        sample.set(warmLight, "inputColor", to: simd_float3(1.0, 0.45, 0.25))
        sample.set(warmLight, "inputIntensity", to: Float(8.0))
        sample.set(warmLight, "inputRadius", to: Float(100.0))
        sample.set(warmLight, "inputShadowStrength", to: Float(0.0))

        sample.connect(grid, "outputPoints", to: spots, "inputPoints")
        sample.connect(spots, "outputPositions", to: wobble, "inputPositions")
        sample.connect(spots, "outputPositions", to: wobbledSpots, "inputA")
        sample.connect(wobble, "outputNoise", to: wobbledSpots, "inputB")
        sample.connect(wobbledSpots, "outputStream", to: placements, "inputPositions")

        sample.connect(spots, "outputPositions", to: tumble, "inputPositions")
        sample.connect(tumble, "outputNoise", to: tumbleApart, "inputStream")
        sample.connect(tumbleApart, "outputX", to: tumbleRotations, "inputX")
        sample.connect(tumbleApart, "outputY", to: tumbleRotations, "inputY")
        sample.connect(tumbleApart, "outputZ", to: tumbleRotations, "inputZ")
        sample.connect(tumbleRotations, "outputStream", to: placements, "inputRotations")

        sample.connect(placements, "outputTransforms", to: pyramids, "inputTransforms")
        sample.connect(pyramidGeometry, "outputGeometry", to: pyramids, "inputGeometry")
        sample.connect(pyramidLook, "outputMaterial", to: pyramids, "inputMaterial")
        sample.connect(wobbleClock, "outputNumber", to: wobble, "inputTime")
        sample.connect(wobbleClock, "outputNumber", to: tumble, "inputTime")

        sample.publishControl(grid, "inputColumns", as: "Grid Columns")
        sample.publishControl(grid, "inputRows", as: "Grid Rows")
        sample.publishControl(wobble, "inputAmplitude", as: "Wobble Size")
        sample.publishControl(wobble, "inputFrequency", as: "Wobble Detail")
        sample.publishControl(wobbleClock, "inputNumber", as: "Wobble Speed")
        sample.publishControl(wobble, "inputCurl", as: "Swirl")
        sample.publishControl(tumble, "inputFrequency", as: "Tumble Detail")
        sample.publishControl(pyramidLook, "inputMetallic", as: "Metal")
        sample.publishControl(pyramidLook, "inputRoughness", as: "Roughness")

        sample.note(introduction, .left)
        sample.note(pipelineNote, .right)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # 09 · Streams: Thousands of Things at Once

    That shimmering sheet is **16,000 pyramids**, every one moving on its own, every frame.

    ### Your graphics card is a crowd

    The main processor (the **CPU**) is a few very clever workers. It does one thing after another, very fast.

    The graphics card (the **GPU**) is *thousands* of simpler workers. Give them one small job, like "add a bit of noise to your position", and every one of them does it to its own item **at the same time**.

    That's how games draw forests, crowds and sparks. Doing a little bit to a huge number of things at once is exactly what the GPU is for.

    ### Streams are the GPU's lists

    In lesson 08 a list was an **array**, which lives on the CPU: great for picking, counting and mixing a handful of things.

    A **stream** is a list that lives on the GPU. Every node with *Stream* in its name works on a whole stream at once, on the GPU. Nothing is copied back to the CPU, so it stays fast however long the list gets.

    ### One shape, sixteen thousand places

    You *could* add 16,000 Mesh nodes. Please don't! An **Instanced Mesh** draws the same geometry and material at every placement in a stream, in one go.

    ### Why it matters

    Lots of exciting things *are* big lists: particles, point clouds, hand and face tracking points, the pixels of a video. Everything here carries straight over.
    """

    static let pipelineNote = """
    ### Follow the stream

    The top row is one long pipeline. Every step happens to all 16,000 items at once:

    1. **Grid of Spots** (*Points Grid*) makes 160 × 100 points.
    2. **Just the Positions** (*Points Decompose*) takes out where each one is.
    3. **Wobble** (*Stream Noise*) looks up a smooth, swirly random value at each position. **Wobble Clock** slides the noise along, so it flows.
    4. **Spots + Wobble** (*Stream Math*, set to *Add*) nudges each position by its noise.
    5. **Spots to Placements** (*Stream Transform Compose*) turns each position into a placement: where it goes *and* how it's turned.
    6. **16,000 Pyramids** (*Instanced Mesh*) draws a pyramid at every placement.

    ### Turning in place

    The middle row is a second noise, **Tumble**, sampled at the same spots. A rotation is described by **4 numbers** (a *quaternion*), so **Tumble X Y Z** splits the noise apart and **Tumble to Rotations** rebuilds it with 4. Each pyramid turns to face wherever its noise points, so neighbours turn together, in waves.

    ### Shiny metal

    **Shiny Look** is a *Physical Material*: it behaves like real stuff, with **Metal** and **Roughness**. Metal reflects the colour of its lights, so two coloured lights, **Cool** and **Warm**, make every turn flash blue or orange.

    ### A clock with a speed knob

    **Wobble Clock** is a *Number Integral*: every frame it adds a little of its *Number*, scaled by how long the frame took. So *Number* is a **speed**: 0.3 means the clock moves 0.3 per second.

    Why not Graph Time × speed? Change the speed and *Graph Time × speed* jumps to a new value at once, so the whole field snaps. The Integral just keeps going from where it is, faster or slower. Use it whenever you want a speed knob you can turn while it runs.

    *Noise* is randomness that changes smoothly: neighbours get similar values, so the sheet ripples instead of fizzing.

    Need a few items back on the CPU? **Stream to Array** copies a stream into an array, and **Stream from Array** goes the other way.
    """

    static let tryThis = """
    ### Try this

    1. In the Inspector's **Published** section, set **Wobble Size** to **0.5**. The sheet tears into a cloud.
    2. Set **Wobble Detail** to **6** for fine, busy ripples, or **0.5** for slow, wide waves.
    3. Switch **Swirl** off: plain noise bunches the pyramids up; Swirl (curl noise) keeps them evenly spread.
    4. Set **Grid Columns** to **500** and **Grid Rows** to **300**: 150,000 pyramids. Your GPU barely notices.
    5. Set **Roughness** to **0.05** for mirror-like glints, or **Metal** to **0** for plastic.
    6. **Change the shape.** Add a **Platonic Solid Geometry** node, set its *Radius* to **0.012**, and wire it into **16,000 Pyramids**' *Geometry*. Try *Tetrahedron*, *Octahedron* or *Dodecahedron* from its *Shape*. Anything with a Geometry output works: a Torus, a Sphere, even 3D Text.
    7. Set **Wobble Speed** to **0** to freeze the moment, then back to **0.3**: it carries on smoothly from where it stopped. Try **-0.3** to run it backwards.
    """
}
