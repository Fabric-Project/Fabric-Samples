import Fabric
import simd

/// Fast things smeared along the way they travel, as a film camera would see them.
@MainActor
enum MotionBlur: SampleLesson
{
    static let fileName = "02 - Motion Blur.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let picture = sample.add(DeferredSubgraphNode(context: context, settings: DeferredSubgraphSettings(deferredMRTEnabled: true)), column: 0, row: 0, named: "Scene as a Picture")
        addPropeller(sample, inside: picture)

        let shutter = sample.add(PostProcessMotionBlurNode(context: context), column: 1, row: 0, named: "Camera Shutter")
        sample.set(shutter, "inputShutterAngle", to: Float(360.0))
        sample.set(shutter, "inputSamples", to: 24)

        sample.connect(picture, "outputColorTexture", to: shutter, "inputImage")
        sample.connect(picture, "outputVelocityTexture", to: shutter, "inputVelocityImage")
        sample.connect(picture, "outputDepthTexture", to: shutter, "inputDepthImage")
        let screen = CameraAndImageProcessing.addScreen(sample, column: 2, row: 0)
        sample.connect(shutter, "outputImage", to: screen, "inputImage")

        sample.publishControl(shutter, "inputShutterAngle", as: "Shutter Angle")
        sample.publishControl(shutter, "inputSamples", as: "Samples")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)
        sample.note(insideNote, .above, inside: picture)

        return sample
    }

    /// Four blades spinning fast, a ball sweeping by, and a post that doesn't move at all.
    private static func addPropeller(_ sample: SampleBuilder, inside picture: SubgraphNode)
    {
        let context = sample.context

        let spin = sample.addClock(rate: 420.0, column: 0, row: 0, named: "Spin (Degrees per Second)", inside: picture)
        let bladeShape = sample.addBox(width: 1.3, height: 0.12, depth: 0.04, column: 2, row: 3, named: "Blade Shape", inside: picture)
        for index in 0..<2
        {
            let angle = sample.addMathExpression("spin + \(index * 90)", column: 1, row: index, named: "Blade \(index + 1) Angle", inside: picture)
            let turn = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 2, row: index, named: "Blade \(index + 1) Turn", inside: picture)
            let look = sample.addPhysicalMaterial(index == 0 ? SampleColors.orange : SampleColors.yellow, roughness: 0.5, column: 3, row: index, named: "Blade \(index + 1) Look", inside: picture)
            let blade = sample.addMesh(bladeShape, look, column: 4, row: index, named: "Blade \(index + 1)", at: simd_float3(-0.75, 0.1, 0.0), inside: picture)
            sample.connect(spin, "outputNumber", to: angle, "spin")
            sample.connect(angle, "result", to: turn, "inputZ")
            sample.connect(turn, "outputOrientation", to: blade, "inputOrientation")
        }

        let clock = sample.addClock(rate: 4.0, column: 0, row: 2, named: "Sweep", inside: picture)
        let sweep = sample.addMathExpression("vec3(0.85, sin(time) * 0.65, 0)", column: 1, row: 2, named: "Ball's Path", inside: picture)
        let ballShape = sample.addSphere(radius: 0.18, column: 2, row: 2, named: "Ball Shape", inside: picture)
        let ballLook = sample.addPhysicalMaterial(SampleColors.blue, roughness: 0.4, column: 3, row: 2, named: "Ball Look", inside: picture)
        let ball = sample.addMesh(ballShape, ballLook, column: 4, row: 2, named: "Ball", inside: picture)
        sample.connect(clock, "outputNumber", to: sweep, "time")
        sample.connect(sweep, "result", to: ball, "inputPosition")

        let postShape = sample.addBox(width: 0.1, height: 1.5, depth: 0.1, column: 3, row: 3, named: "Post Shape", inside: picture)
        let postLook = sample.addPhysicalMaterial(SampleColors.grey, roughness: 0.8, column: 3, row: 4, named: "Post Look", inside: picture)
        sample.addMesh(postShape, postLook, column: 4, row: 3, named: "Still Post", at: simd_float3(0.3, 0.0, -0.3), inside: picture)

        let light = sample.add(DirectionalLightNode(context: context), column: 4, row: 4, named: "Light", inside: picture)
        sample.set(light, "inputPosition", to: simd_float3(1.5, 2.5, 5.0))
        sample.set(light, "inputIntensity", to: Float(3.0))
        sample.set(light, "inputShadowStrength", to: Float(0.0))
    }

    static let introduction = """
    # Motion Blur

    Wave your hand in front of your face. It smears. Film cameras do that too, because the shutter stays open for a moment while things move. Computer pictures are perfectly sharp every frame, which can make fast things look like they're stuttering.

    ### Three pictures

    **Scene as a Picture** (*Render To Image and Depth*) gives:

    - **Color**: what you'd see.
    - **Velocity**: how far, and which way, every pixel moved since the last frame.
    - **Depth**: how far away each pixel is, so blurred things in front don't smudge what's behind.

    You only get *Velocity* with **Deferred MRT** turned on in its settings. It's on here.

    **Camera Shutter** (*Post Process Motion Blur*) uses them to smear each pixel along its own path.

    ### What to look for

    - The **blade tips** blur more than the middle. They travel further.
    - The **ball** blurs most halfway, and is sharp at the top and bottom, where it turns around.
    - The **grey post** never blurs. It isn't moving.
    """

    static let tryThis = """
    ### Try this

    1. Set **Shutter Angle** to **0** to turn it off. Film normally uses **180**.
    2. Set it to **1080** for a dreamy smear.
    3. Set **Samples** to **4**. You can see the separate copies. More is smoother, and more work.
    4. Put a **Depth Of Field** after it, for the full film look.
    """

    static let insideNote = """
    ### Inside Scene as a Picture

    An ordinary scene. Nothing in here knows about blur: Fabric remembers where every Mesh was in the last frame, and works out its speed from that.
    """
}
