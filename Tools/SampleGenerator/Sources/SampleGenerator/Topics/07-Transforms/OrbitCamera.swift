import Fabric
import simd

/// The viewer walks round a still scene: the mouse steers, and left alone it drifts.
@MainActor
enum OrbitCamera: SampleLesson
{
    static let fileName = "03 - Orbit with the Mouse.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let cursor = sample.add(CursorNode(context: context), column: 0, row: 0, named: "Mouse")
        let apart = sample.add(DecomposeVectorNode(context: context, strategy: VectorType.float2), column: 1, row: 0, named: "Mouse X and Y")
        sample.connect(cursor.outputCursorPositionInFabricUnits, to: sample.port(apart, "inputVector"))
        let drift = sample.addClock(rate: 12.0, column: 1, row: 1, named: "Drift (Degrees per Second)")

        let around = sample.addMathExpression("drift - mouse * 180", column: 2, row: 0, named: "How Far Round")
        let up = sample.addMathExpression("clamp(-22 + mouse * 80, -80, 0)", column: 2, row: 1, named: "How High")
        let smoothAround = sample.add(NumberSmoothNode(context: context), column: 3, row: 0, named: "Glide Round")
        let smoothUp = sample.add(NumberSmoothNode(context: context), column: 3, row: 1, named: "Glide Up")
        sample.connect(apart, "outputComponent0", to: around, "mouse")
        sample.connect(drift, "outputNumber", to: around, "drift")
        sample.connect(apart, "outputComponent1", to: up, "mouse")
        sample.connect(around, "result", to: smoothAround, "inputNumber")
        sample.connect(up, "result", to: smoothUp, "inputNumber")

        // The chain: turn round, tilt, then back away
        let turnAngle = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 4, row: 1, named: "Round Angle")
        let tiltAngle = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 5, row: 1, named: "Tilt Angle")
        let turn = sample.add(RotateTransformNode(context: context), column: 5, row: 0, named: "1. Turn Round")
        let tilt = sample.add(RotateTransformNode(context: context), column: 6, row: 0, named: "2. Tilt")
        let back = sample.add(TranslateTransformNode(context: context), column: 7, row: 0, named: "3. Step Back")
        sample.set(back, "inputTranslation", to: simd_float3(0.0, 0.0, 5.0))
        let place = sample.add(DecomposeTransformNode(context: context, strategy: TransformCompositionMode.trs), column: 8, row: 0, named: "Where That Ends Up")
        let camera = sample.add(PerspectiveCameraNode(context: context), column: 9, row: 0, named: "Camera")
        sample.connect(smoothAround, "outputNumber", to: turnAngle, "inputY")
        sample.connect(smoothUp, "outputNumber", to: tiltAngle, "inputX")
        sample.connect(turnAngle, "outputOrientation", to: turn, "inputRotation")
        sample.connect(turn, "outputTransform", to: tilt, "inputTransform")
        sample.connect(tiltAngle, "outputOrientation", to: tilt, "inputRotation")
        sample.connect(tilt, "outputTransform", to: back, "inputTransform")
        sample.connect(back, "outputTransform", to: place, "inputTransform")
        sample.connect(place, "outputTranslation", to: camera, "inputPosition")
        sample.connect(place, "outputRotation", to: camera, "inputOrientation")

        // Something worth walking round. None of it moves.
        let floorShape = sample.add(CircleGeometryNode(context: context), column: 7, row: 2, named: "Floor Shape")
        sample.set(floorShape, "inputSize", to: Float(2.2))
        let floorLook = sample.addPhysicalMaterial(simd_float4(0.5, 0.5, 0.55, 1.0), roughness: 0.9, column: 8, row: 2, named: "Floor Look")
        let layFlat = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 8, row: 1, named: "Lay It Flat")
        sample.set(layFlat, "inputX", to: Float(-90.0))
        let floor = sample.addMesh(floorShape, floorLook, column: 9, row: 2, named: "Floor", at: simd_float3(0.0, -0.5, 0.0))
        sample.connect(layFlat, "outputOrientation", to: floor, "inputOrientation")

        let pieces: [(name: String, shape: Node, color: simd_float4, spot: simd_float3)] = [
            ("Box", sample.addBox(width: 0.6, height: 1.2, depth: 0.6, column: 7, row: 3, named: "Box Shape"), SampleColors.blue, simd_float3(-0.9, 0.1, 0.0)),
            ("Ball", sample.addSphere(radius: 0.4, column: 7, row: 4, named: "Ball Shape"), SampleColors.orange, simd_float3(0.8, -0.1, 0.6)),
            ("Ring", sample.addRing(radius: 0.4, tubeRadius: 0.12, column: 7, row: 5, named: "Ring Shape"), SampleColors.green, simd_float3(0.3, -0.38, -1.0)),
        ]
        for (index, piece) in pieces.enumerated()
        {
            let look = sample.addPhysicalMaterial(piece.color, roughness: 0.45, column: 8, row: index + 3, named: "\(piece.name) Look")
            sample.addMesh(piece.shape, look, column: 9, row: index + 3, named: piece.name, at: piece.spot)
        }

        let sun = sample.add(DirectionalLightNode(context: context), column: 9, row: 6, named: "Sunlight")
        sample.set(sun, "inputPosition", to: simd_float3(3.0, 6.0, 4.0))
        sample.set(sun, "inputIntensity", to: Float(2.5))
        let sky = sample.add(DirectionalLightNode(context: context), column: 9, row: 7, named: "Sky Light")
        sample.set(sky, "inputPosition", to: simd_float3(-4.0, 3.0, -5.0))
        sample.set(sky, "inputColor", to: simd_float3(0.55, 0.7, 1.0))
        sample.set(sky, "inputIntensity", to: Float(1.0))
        sample.set(sky, "inputShadowStrength", to: Float(0.0))

        sample.publishControl(drift, "inputNumber", as: "Drift Speed")
        sample.publishControl(back, "inputTranslation", as: "Step Back")
        sample.publishControl(smoothAround, "inputSmoothing", as: "Glide")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Orbit with the Mouse

    Nothing in this scene moves. **You** do. Slide the mouse sideways to walk round it, and up or down to look from higher or lower.

    ### Three steps, in this order

    Imagine standing in the middle of the room:

    1. **Turn Round**: face a new way.
    2. **Tilt**: look up or down.
    3. **Step Back**: walk 5 units backwards, whichever way "backwards" now is.

    You always end up 5 units away, looking at the middle. That's a chain of **transforms**: each step starts from where the last one left off.

    ### Why not turn last?

    Step back first and *then* turn, and you'd be outside, spinning on the spot. The order of a chain matters.

    ### The finishing touches

    - **Where That Ends Up** splits the result into a *position* and an *orientation* for the **Camera**.
    - The two **Glide** nodes (*Smooth*) take the jerks out of the mouse.
    - **How High** uses `clamp`, so you can't go through the floor or over the top.
    """

    static let tryThis = """
    ### Try this

    1. Set **Drift Speed** to **0** to stop it moving by itself.
    2. Change the last number of **Step Back**: 3 is close, 10 is far.
    3. Wire **Turn Round** straight into **Step Back**, skipping the tilt.
    4. To aim at something that *moves*, see *Chase Camera* in the Orientation topic.
    """
}
