import Fabric
import simd

/// Two googly eyes that watch the cursor.
@MainActor
enum EyesFollowTheMouse: SampleLesson
{
    static let fileName = "04 - Eyes Follow the Mouse.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let cursor = sample.add(CursorNode(context: context), column: 0, row: 0, named: "Mouse")
        let mouseInTheWorld = sample.addMathExpression("in mouse: vec2; out target = vec3(mouse.x * 1.78, mouse.y * 1.78, depth)", column: 1, row: 0, named: "Mouse in the World")
        sample.set(mouseInTheWorld, "depth", to: Float(0.9))

        let faceForward = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 1, row: 1, named: "Face Forward")
        sample.set(faceForward, "inputY", to: Float(180.0))

        let ballShape = sample.addSphere(radius: eyeRadius, column: 1, row: 2, named: "Eyeball Shape")
        let ballLook = sample.addPhysicalMaterial(simd_float4(1.0, 1.0, 1.0, 1.0), roughness: 0.25, column: 1, row: 3, named: "White")
        let irisShape = sample.add(CircleGeometryNode(context: context), column: 1, row: 4, named: "Iris Shape")
        sample.set(irisShape, "inputSize", to: Float(0.19))
        let irisLook = sample.addColorMaterial(simd_float4(0.1, 0.5, 0.75, 1.0), column: 1, row: 5, named: "Iris Color")
        let pupilShape = sample.add(CircleGeometryNode(context: context), column: 1, row: 6, named: "Pupil Shape")
        sample.set(pupilShape, "inputSize", to: Float(0.1))
        let pupilLook = sample.addColorMaterial(simd_float4(0.0, 0.0, 0.0, 1.0), column: 1, row: 7, named: "Black")

        for (index, eye) in [("Left", Float(-0.5)), ("Right", Float(0.5))].enumerated()
        {
            let (side, across) = eye
            let row = index * 4

            let place = sample.add(PassThroughNode<simd_float3>(context: context), column: 2, row: row, named: "\(side) Eye Spot")
            sample.set(place, "input", to: simd_float3(across, 0.0, 0.0))
            let aim = OrientationParts.addAim(sample, column: 3, row: row, named: "\(side) Eye Looks")
            let surface = sample.addMathExpression("""
            in eye: vec3; in target: vec3;
            let direction = normalize(target - eye);
            out iris = eye + direction * 0.405;
            out pupil = eye + direction * 0.415
            """, column: 3, row: row + 1, named: "Where the Iris Sits")

            let eyeball = sample.addMesh(ballShape, ballLook, column: 4, row: row, named: "\(side) Eyeball")
            let iris = sample.addMesh(irisShape, irisLook, column: 4, row: row + 1, named: "\(side) Iris")
            let pupil = sample.addMesh(pupilShape, pupilLook, column: 4, row: row + 2, named: "\(side) Pupil")

            sample.connect(place, "output", to: aim, "inputPosition")
            sample.connect(place, "output", to: surface, "eye")
            sample.connect(place, "output", to: eyeball, "inputPosition")
            sample.connect(mouseInTheWorld, "target", to: aim, "inputTarget")
            sample.connect(mouseInTheWorld, "target", to: surface, "target")
            sample.connect(faceForward, "outputOrientation", to: aim, "inputAimOffset")
            sample.connect(surface, "iris", to: iris, "inputPosition")
            sample.connect(surface, "pupil", to: pupil, "inputPosition")
            for disc in [iris, pupil]
            {
                sample.connect(aim, "outputOrientation", to: disc, "inputOrientation")
                sample.set(disc, "inputCastsShadow", to: false)
            }
        }

        let light = OrientationParts.addLight(sample, column: 4, row: 3)
        sample.set(light, "inputShadowStrength", to: Float(0.0))

        sample.connect(cursor.outputCursorPositionInFabricUnits, to: sample.port(mouseInTheWorld, "mouse"))

        sample.publishControl(mouseInTheWorld, "depth", as: "How Far in Front")
        sample.publishControl(irisLook, "inputColor", as: "Eye Color")
        sample.publishControl(pupilShape, "inputSize", as: "Pupil Size")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    private static let eyeRadius: Float = 0.4

    static let introduction = """
    # Eyes Follow the Mouse

    Move your mouse over the output. They're watching.

    ### Put the mouse in the world

    The mouse is flat: it only has *X* and *Y*. To look at it, the eyes need a real 3D place. **Mouse in the World** stretches *Units* to match what the starting camera sees, and adds a **depth**: how far in front of the eyes the mouse floats.

    ### Two eyes, two aims

    Each eye has its own *Target* aim, because each one looks from a different place. Bring the mouse between them and they go **cross-eyed**. Share one aim for both and they'd stay perfectly parallel, which looks strangely lifeless.

    ### Keeping the iris on the eye

    - **Where the Iris Sits** starts at the middle of the eye and steps out toward the target, just past the surface.
    - The aim turns the iris so it lies flat against the eye.
    - A circle's front is its **+Z** side, so **Face Forward** turns it halfway round (*Y* = 180) as the *Aim Offset*.
    """

    static let tryThis = """
    ### Try this

    1. Lower **How Far in Front** to **0.5** for extra-crossed eyes. Raise it to **5** for a distant stare.
    2. Make them sleepy: put a **Smooth** node on the mouse with a lot of smoothing. Better still, set it to **Spring** for googly eyes.
    3. Wire the mouse's *Tap* to *Pupil Size* to make them react.
    4. Use your face instead: take a point from **Face Pose Analysis** in place of the mouse. They'll watch *you*.
    """
}
