import Fabric
import simd

/// One animated model drawn many times, each a moment behind the last.
/// From the older "Model Iteration".
@MainActor
enum IteratingAModel: SampleLesson
{
    static let fileName = "02 - Iterating a Model.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let clock = sample.add(NumberIntegralNode(context: context), column: 0, row: 0, named: "Playback Speed")
        sample.set(clock, "inputNumber", to: Float(0.5))
        let spread = sample.add(PassThroughNode<Float>(context: context), column: 0, row: 1, named: "Delay Between Models")
        sample.set(spread, "input", to: Float(0.15))

        let iterator = sample.add(IteratorNode(context: context), column: 1, row: 0, named: "Repeat the Model")
        sample.set(iterator, "inputIteratonCount", to: 24)

        // Inside: place and time both come from which turn it is
        let info = sample.add(IteratorInfoNode(context: context), column: 0, row: 0, named: "Which Turn Is It?", inside: iterator)
        let place = sample.addMathExpression("vec3(progress * 3 - 1.5, 0, 0)", column: 1, row: 0, named: "Place in the Row", inside: iterator)
        let moment = sample.addMathExpression("playhead + index * delay", column: 1, row: 1, named: "This One's Moment", inside: iterator)
        let loop = sample.add(NumberBinaryOperator(context: context), column: 2, row: 1, named: "Loop at the End", inside: iterator)
        sample.set(loop, "inputParam", to: "Modulo")
        let model = sample.add(ModelMeshNode(context: context), column: 3, row: 0, named: "Model", inside: iterator)
        sample.set(model, "inputFilePathParam", to: SampleAssets.gyroscopeModel)
        sample.set(model, "inputScale", to: simd_float3(repeating: 0.005))

        sample.connect(info.outputProgress, to: sample.port(place, "progress"))
        sample.connect(info.outputIndex, to: sample.port(moment, "index"))
        sample.connect(place, "result", to: model, "inputPosition")
        sample.connect(moment, "result", to: loop, "inputNumber1")
        sample.connect(model, "outputDuration", to: loop, "inputNumber2")
        sample.connect(loop, "outputNumber", to: model, "inputTime")

        let playheadInlet = sample.publish(moment, "playhead", as: "Playhead", from: iterator)
        let delayInlet = sample.publish(moment, "delay", as: "Delay", from: iterator)
        sample.connect(sample.port(clock, "outputNumber"), to: playheadInlet)
        sample.connect(sample.port(spread, "output"), to: delayInlet)

        // The set: a seamless backdrop, one light, a camera that sways
        let backdropShape = sample.add(CycloramaGeometryNode(context: context), column: 2, row: 1, named: "Backdrop Shape")
        sample.set(backdropShape, "inputWidth", to: Float(8.0))
        let backdropLook = sample.addPhysicalMaterial(simd_float4(0.8, 0.8, 0.8, 1.0), roughness: 0.9, column: 2, row: 2, named: "Backdrop Look")
        sample.addMesh(backdropShape, backdropLook, column: 3, row: 1, named: "Backdrop", at: simd_float3(0.0, -0.3, -1.0))

        let light = sample.add(DirectionalLightNode(context: context), column: 3, row: 2, named: "Light")
        sample.set(light, "inputPosition", to: simd_float3(1.0, 3.0, 4.0))
        sample.set(light, "inputIntensity", to: Float(2.5))
        sample.set(light, "inputShadowStrength", to: Float(1.0))

        let time = sample.add(CurrentTimeNode(context: context), column: 0, row: 3, named: "Seconds")
        let sway = sample.addMathExpression("vec3(sin(seconds * 0.5) * 1.5, 1, 3.7)", column: 1, row: 3, named: "Swaying Spot")
        let aim = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.target), column: 2, row: 3, named: "Look at the Middle")
        sample.set(aim, "inputTarget", to: simd_float3.zero)
        let camera = sample.add(PerspectiveCameraNode(context: context), column: 3, row: 3, named: "Camera")
        sample.connect(time, "outputNumber", to: sway, "seconds")
        sample.connect(sway, "result", to: aim, "inputPosition")
        sample.connect(sway, "result", to: camera, "inputPosition")
        sample.connect(aim, "outputOrientation", to: camera, "inputOrientation")

        sample.publishControl(iterator, "inputIteratonCount", as: "How Many")
        sample.publishControl(clock, "inputNumber", as: "Playback Speed")
        sample.publishControl(spread, "input", as: "Delay Between Models")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)
        sample.note(insideNote, .left, inside: iterator)

        return sample
    }

    static let introduction = """
    # Iterating a Model

    One animated model, drawn again and again, each copy a **moment behind** the one before. Together they spread a movement out in space, like a flip book laid on a table.

    ### Two things change each turn

    - **Where** it is: a little further along the row.
    - **When** it is: a little further into its animation.

    The model is loaded **once**. Every turn poses that same model and draws it, so twenty-four copies don't mean twenty-four files in memory.

    ### Time lives outside

    **Playback Speed** is a *Number Integral*, so it must stay *outside* the Iterator, where it adds up once a frame. Its total goes in through the published **Playhead** port, and each turn adds its own delay.
    """

    static let tryThis = """
    ### Try this

    1. Set **Delay Between Models** to **0**: they all move as one. Try **0.02** for a ripple.
    2. Set **How Many** to **60**.
    3. Step inside and change **Place in the Row** to a ring: `vec3(cos(progress * 6.28), 0, sin(progress * 6.28)) * 1.2`
    4. Choose your own animated model in **Model**'s *File Path*.

    > **Seeing nothing?** The file is in `Fabric-Samples/Assets/Models`. If you moved this document, choose the file again.
    """

    static let insideNote = """
    ### Inside: where and when

    **Place in the Row** uses *Iterator Progress* (0 to 1), so the row always fills the same width.

    **This One's Moment** uses *Current Iteration* (0, 1, 2…), so the gap in time between neighbours stays the same however many there are.

    **Loop at the End** wraps each copy's time at the model's own *Duration*.
    """
}
