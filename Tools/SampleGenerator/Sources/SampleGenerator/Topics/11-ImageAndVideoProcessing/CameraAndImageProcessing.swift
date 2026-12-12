import Fabric
import simd

/// A camera through a chain of three effects.
/// From the older "4a - Camera and Image Processing".
@MainActor
enum CameraAndImageProcessing: SampleLesson
{
    static let fileName = "01 - Camera and Image Processing.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let camera = addCamera(sample, column: 0, row: 0)

        let twoTone = sample.addImageEffect("Effects/ColorEffect/DuoTone.metal", column: 1, row: 0, named: "Two Colors")
        sample.set(twoTone, "Dark Color", to: simd_float4(0.05, 0.0, 0.2, 1.0))
        sample.set(twoTone, "Light Color", to: simd_float4(1.0, 0.5, 0.2, 1.0))

        let mirrors = sample.addImageEffect("Effects/Tile/Kaliedoscope.metal", column: 2, row: 0, named: "Mirrors")
        sample.set(mirrors, "Segment Count", to: Float(6.0))

        let spin = sample.add(NumberLFONode(context: sample.context), column: 0, row: 1, named: "Slow Loop")
        sample.set(spin, "inputWaveform", to: "Sawtooth Up")
        sample.set(spin, "inputPeriod", to: Float(30.0))
        let phase = sample.add(NumberRemapNode(context: sample.context), column: 1, row: 1, named: "0–1 to One Turn")
        sample.set(phase, "inputNewMaxNumber", to: Float.pi * 2.0)

        let levels = sample.addImageEffect("Effects/ColorAdjust/Levels.metal", column: 3, row: 0, named: "Contrast")
        sample.set(levels, "Input Min", to: simd_float3(repeating: 0.05))
        sample.set(levels, "Input Max", to: simd_float3(repeating: 0.85))

        let screen = addScreen(sample, column: 4, row: 0)

        sample.connect(camera, "outputTexturePort", to: twoTone, "Image")
        sample.connect(twoTone, "outputImage0", to: mirrors, "Image")
        sample.connect(spin, "outputValue", to: phase, "inputNumber")
        sample.connect(phase, "outputNumber", to: mirrors, "Phase")
        sample.connect(mirrors, "outputImage0", to: levels, "Image")
        sample.connect(levels, "outputImage0", to: screen, "inputImage")

        sample.publishControl(twoTone, "Dark Color", as: "Dark Color")
        sample.publishControl(twoTone, "Light Color", as: "Light Color")
        sample.publishControl(mirrors, "Segment Count", as: "Mirror Count")
        sample.publishControl(spin, "inputPeriod", as: "Seconds per Turn")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    /// The built-in camera most Macs have. Every camera sample starts here.
    static func addCamera(_ sample: SampleBuilder, column: Int, row: Int) -> CameraProviderNode
    {
        let camera = sample.add(CameraProviderNode(context: sample.context), column: column, row: row, named: "Camera")
        sample.set(camera, "inputCamera", to: "FaceTime HD Camera")
        return camera
    }

    /// An Image Mesh wide enough to fill the starting view's height.
    static func addScreen(_ sample: SampleBuilder, column: Int, row: Int) -> Node
    {
        let screen = sample.addRegisteredNode(listedAs: "Image Mesh", column: column, row: row, named: "Screen")
        sample.set(screen, "inputSize", to: Float(2.0))
        sample.set(screen, "inputSizingDimension", to: "Height")
        return screen
    }

    /// What to do when a camera sample shows nothing.
    static let cameraHelp = """
    > **No picture?** Click **Camera** and choose yours under *Device Name*. The first time, macOS asks to let Fabric use the camera: say yes, or allow it later in *System Settings → Privacy & Security → Camera*.
    """

    static let introduction = """
    # Camera and Image Processing

    An **image** in Fabric is a value like any other. It comes out of one node, goes into the next, and each one changes it a little.

    **Camera → Two Colors → Mirrors → Contrast → Screen**

    - **Two Colors** (*Duo Tone*) paints the dark parts one color and the light parts another.
    - **Mirrors** (*Kaliedoscope*) repeats a slice around the middle.
    - **Contrast** (*Levels*) makes darks darker and lights lighter.
    - **Screen** (*Image Mesh*) draws the result, keeping its proportions.

    All of it runs on the graphics card, every frame. You can chain a lot of effects before it slows down.

    \(cameraHelp)
    """

    static let tryThis = """
    ### Try this

    1. Slide **Mirror Count** up and down. Pick two wild colors.
    2. **Order matters.** Put **Mirrors** first and **Two Colors** after. Same look? Now try it with a *Pixelate* in the chain.
    3. Wire **Camera** straight into **Screen** to see the plain picture.
    4. Open the Sidebar's *Image* section and drop anything into the middle of the chain.
    5. Swap **Camera** for an **Image Provider**, a **Movie Provider** or a **Test Card**. Nothing after it needs to change.
    """
}
