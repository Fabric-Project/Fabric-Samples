import Fabric
import simd

/// The distance between two fingertips, smoothed, drives an effect.
/// From the older "02 - Hand Tracking Control".
@MainActor
enum PinchToPixelate: SampleLesson
{
    static let fileName = "03 - Pinch to Pixelate.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let camera = CameraAndImageProcessing.addCamera(sample, column: 0, row: 0)
        let hand = sample.add(HandPoseAnalysisNode(context: context), column: 1, row: 0, named: "Find a Hand")

        let thumbTip = sample.add(ArrayLastValueNode(context: context, portType: .Vector2), column: 2, row: 0, named: "Thumb Tip")
        let fingerTip = sample.add(ArrayLastValueNode(context: context, portType: .Vector2), column: 2, row: 1, named: "Index Fingertip")
        let gap = sample.add(DistanceNode(context: context, portType: .Vector2), column: 3, row: 0, named: "Gap Between Them")

        let steady = sample.add(NumberSmoothNode(context: context, strategy: SmoothFilterMode.oneEuro), column: 4, row: 0, named: "Steady")
        sample.set(steady, "inputResponsiveness", to: Float(0.5))

        let amount = sample.add(NumberRemapNode(context: context), column: 5, row: 0, named: "Gap to Pixel Size")
        sample.set(amount, "inputMinNumber", to: Float(0.05))
        sample.set(amount, "inputMaxNumber", to: Float(0.4))
        sample.set(amount, "inputNewMinNumber", to: Float(0.001))
        sample.set(amount, "inputNewMaxNumber", to: Float(0.1))
        sample.set(amount, "inputClamp", to: true)

        let pixelate = sample.addImageEffect("Effects/Descimate/Pixelate.metal", column: 6, row: 0, named: "Pixelate")
        let backdrop = KeypointOverlay.addBackdrop(sample, column: 7, row: 0)

        // A bar that shows the number, so you can see what you're controlling
        let barShape = sample.add(CapsuleGeometryNode(context: context), column: 5, row: 2, named: "Bar Shape")
        sample.set(barShape, "inputRadius", to: Float(0.02))
        let barLook = sample.addColorMaterial(simd_float4(1.0, 0.9, 0.3, 1.0), column: 6, row: 2, named: "Bar Color")
        let bar = sample.addMesh(barShape, barLook, column: 7, row: 2, named: "Gap Bar", at: simd_float3(0.85, 0.0, 0.1))
        sample.set(bar, "inputRenderOrder", to: 1)

        sample.connect(camera, "outputTexturePort", to: hand, "inputImage")
        sample.connect(hand, "outputThumb", to: thumbTip, "inputPort")
        sample.connect(hand, "outputIndex", to: fingerTip, "inputPort")
        sample.connect(thumbTip, "outputPort", to: gap, "inputA")
        sample.connect(fingerTip, "outputPort", to: gap, "inputB")
        sample.connect(gap, "outputDistance", to: steady, "inputNumber")
        sample.connect(steady, "outputNumber", to: amount, "inputNumber")
        sample.connect(steady, "outputNumber", to: barShape, "inputHeight")
        sample.connect(amount, "outputNumber", to: pixelate, "Amount")
        sample.connect(camera, "outputTexturePort", to: pixelate, "Image")
        sample.connect(pixelate, "outputImage0", to: backdrop, "inputImage")

        sample.publishControl(steady, "inputSmoothing", as: "Smoothing")
        sample.publishControl(amount, "inputNewMaxNumber", as: "Biggest Pixels")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Pinch to Pixelate

    Hold your hand up to the camera. **Pinch** your thumb and index finger together, then spread them. The picture turns to blocks as you open them.

    ### Your hand is now a slider

    Follow the top row:

    1. **Find a Hand** gives a list of points for each finger.
    2. **Thumb Tip** and **Index Fingertip** take the *last* point of each list.
    3. **Gap Between Them** (*Distance*) measures how far apart they are. One number!
    4. **Steady** smooths it. Tracking always trembles a little, and a trembling number makes a trembling effect.
    5. **Gap to Pixel Size** stretches the number to fit what **Pixelate** wants. *Clamp* keeps it in range.

    **Gap Bar** draws the same number as a bar, so you can see what you're controlling. Handy while building.

    ### The big idea

    Once something is *a number*, it can drive anything: a size, a color, a camera, a sound.

    \(CameraAndImageProcessing.cameraHelp)
    """

    static let tryThis = """
    ### Try this

    1. Set **Smoothing** to **0** to see the raw trembling, then to **0.9** to feel the lag. The best setting is in between.
    2. Swap **Pixelate** for **Twirl** or **Gaussian Blur**.
    3. Use a different finger: wire *Little* into **Index Fingertip** instead.
    4. Wire **Steady** into a light's *Intensity* or a camera's position.
    """
}
