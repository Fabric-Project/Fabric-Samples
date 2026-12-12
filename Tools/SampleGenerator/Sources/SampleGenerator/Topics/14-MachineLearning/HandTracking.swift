import Fabric

/// Every finger joint, as dots over the camera.
/// From the older "01 - Hand Tracking".
@MainActor
enum HandTracking: SampleLesson
{
    static let fileName = "02 - Hand Tracking.fabric"

    static let fingerArrays = ["outputThumb", "outputIndex", "outputMiddle", "outputRing", "outputLittle"]

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let camera = CameraAndImageProcessing.addCamera(sample, column: 0, row: 0)
        let hand = sample.add(HandPoseAnalysisNode(context: sample.context), column: 1, row: 0, named: "Find a Hand")
        let backdrop = KeypointOverlay.addBackdrop(sample, column: 1, row: 1)

        sample.connect(camera, "outputTexturePort", to: hand, "inputImage")
        sample.connect(camera, "outputTexturePort", to: backdrop, "inputImage")
        KeypointOverlay.addDots(sample, from: hand, pointArrays: fingerArrays, radius: 0.015, firstColumn: 2)

        sample.publishControl(hand, "inputHandCount", as: "Hands to Find")

        sample.note(introduction, .left)
        sample.note(KeypointOverlay.pipelineNote, .right)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Hand Tracking

    **Find a Hand** (*Hand Pose Analysis*) finds your hand in each camera frame and gives you five lists of points, one for each finger. Each list runs along the finger, from the palm out to the **tip**.

    The order matters: the *last* point of a list is always the fingertip. The next sample, *Pinch to Pixelate*, is built on that.

    ### The same recipe as faces

    Past the tracking node, this graph is the same as *Face Tracking*. Both give lists of 2D points, so both can be drawn the same way.

    \(CameraAndImageProcessing.cameraHelp)
    """

    static let tryThis = """
    ### Try this

    1. Set **Hands to Find** to **2** and hold up both.
    2. Dots only on the thumb: wire **Find a Hand**'s *Thumb* straight into **All X, All Y**.
    3. Swap **Dot Shape** for a **Box Geometry** or **2D Text Geometry**.
    4. Draw lines instead of dots: wire **Back Together in 3D** into a *Stream from Array*, then *Points Compose*, then *Points to Line Geometry*, then a *Mesh*.
    """
}
