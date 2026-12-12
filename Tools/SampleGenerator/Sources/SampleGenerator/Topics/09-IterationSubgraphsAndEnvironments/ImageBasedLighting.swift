import Fabric
import simd

/// A scene lit by nothing but a photo of a room.
@MainActor
enum ImageBasedLighting: SampleLesson
{
    static let fileName = "04 - Image Based Lighting.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let studioPhoto = sample.add(ImageProviderNode(context: context), column: 0, row: 0, named: "Photo of a Studio")
        sample.set(studioPhoto, "inputFilePathParam", to: SampleAssets.studioEnvironment)
        let studio = sample.add(EnvironmentNode(context: context), column: 1, row: 0, named: "Studio")
        sample.connect(studioPhoto, "outputTexturePort", to: studio, "inputEnvironmentTexture")

        // The photo itself, all around
        _ = sample.addRegisteredNode(listedAs: "Skybox", column: 3, row: 0, named: "Show the Photo", inside: studio)

        let shape = sample.addSphere(radius: 0.5, column: 2, row: 1, named: "Ball Shape", inside: studio)
        // In a triangle, so none hides behind the others for long
        let balls: [(name: String, color: simd_float4, roughness: Float, metallic: Float, place: simd_float3)] = [
            ("Chrome", simd_float4(1.0, 1.0, 1.0, 1.0), 0.02, 1.0, simd_float3(-0.7, 0.0, 0.4)),
            ("Brushed Gold", simd_float4(1.0, 0.77, 0.34, 1.0), 0.35, 1.0, simd_float3(0.0, 0.0, -0.8)),
            ("Red Plastic", simd_float4(0.9, 0.06, 0.04, 1.0), 0.2, 0.0, simd_float3(0.7, 0.0, 0.4)),
        ]
        for (index, ball) in balls.enumerated()
        {
            let look = sample.addPhysicalMaterial(ball.color, roughness: ball.roughness, metallic: ball.metallic, column: 2, row: index + 2, named: "\(ball.name) Look", inside: studio)
            sample.addMesh(shape, look, column: 3, row: index + 2, named: ball.name, at: ball.place, inside: studio)
        }

        // A camera that circles, so the reflections slide
        let clock = sample.add(NumberIntegralNode(context: context), column: 0, row: 1, named: "Walking Speed", inside: studio)
        sample.set(clock, "inputNumber", to: Float(0.25))
        let cameraSpot = sample.addMathExpression("vec3(sin(time) * 4, 0.6, cos(time) * 4)", column: 1, row: 1, named: "Walk Around", inside: studio)
        let aim = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.target), column: 2, row: 0, named: "Look at the Middle", inside: studio)
        sample.set(aim, "inputTarget", to: simd_float3.zero)
        let camera = sample.add(PerspectiveCameraNode(context: context), column: 3, row: 1, named: "Camera", inside: studio)
        sample.connect(clock, "outputNumber", to: cameraSpot, "time")
        sample.connect(cameraSpot, "result", to: aim, "inputPosition")
        sample.connect(cameraSpot, "result", to: camera, "inputPosition")
        sample.connect(aim, "outputOrientation", to: camera, "inputOrientation")

        sample.publishControl(studio, "inputEnvironmentIntensity", as: "Studio Brightness")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)
        sample.note(insideNote, .left, inside: studio)

        return sample
    }

    static let introduction = """
    # Image Based Lighting

    There isn't a single light in this scene. All the light comes from **a photo**.

    ### Surrounded by a picture

    **Photo of a Studio** is a 360° picture of a real room, wrapped around the scene like the inside of a ball. Every surface looks out at it, and picks up light from the part it faces. The windows in the photo really do light the balls.

    That's why it looks so natural: real light comes from *everywhere*.

    ### Why a special file?

    It's an **HDR** file. An ordinary photo stops at "white". An HDR remembers that the window is a *hundred times* brighter than the wall, and that's what makes it work as a light.

    Free ones are easy to find: search for "HDRI".

    ### It only works inside

    **Studio** is a *Skybox Subgraph Node*. Only objects **inside** it are lit by the photo. Double-click to see them.

    > **All black?** The photo is in `Fabric-Samples/Assets/Environments`. If you moved this document, choose the file again in **Photo of a Studio**.
    """

    static let tryThis = """
    ### Try this

    1. Lower **Studio Brightness**.
    2. Choose a different HDR in **Photo of a Studio**: a forest, a street at night.
    3. Inside, delete **Show the Photo**. The light stays, and only the background goes.
    4. Add a **Directional Light** inside for a crisp shadow. The photo gives soft light everywhere, but casts no shadows of its own.
    """

    static let insideNote = """
    ### Inside the Studio

    - **Show the Photo** (*Skybox*) draws the room behind everything.
    - **Chrome** reflects it like a mirror, **Brushed Gold** blurs and tints it, and **Red Plastic** keeps its own color with a shine on top.
    - **Walk Around** moves the camera in a circle, and **Look at the Middle** keeps it aimed. The reflections slide as you go. *Chase Camera* in the Orientation topic has more on aiming.
    """
}
