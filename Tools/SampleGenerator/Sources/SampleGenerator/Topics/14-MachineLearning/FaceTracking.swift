import Fabric

/// Every landmark of a face, as dots over the camera.
/// From the older "01 - Face Tracking".
@MainActor
enum FaceTracking: SampleLesson
{
    static let fileName = "01 - Face Tracking.fabric"

    static let pointArrays = [
        "outputFaceContour", "outputLeftEye", "outputRightEye", "outputLeftPupil", "outputRightPupil",
        "outputLeftEyebrow", "outputRightEyebrow", "outputNose", "outputNoseCrest", "outputMedianLine",
        "outputInnerLips", "outputOuterLips",
    ]

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let camera = CameraAndImageProcessing.addCamera(sample, column: 0, row: 0)
        let face = sample.add(FacePoseAnalysisNode(context: sample.context), column: 1, row: 0, named: "Find a Face")
        let backdrop = KeypointOverlay.addBackdrop(sample, column: 1, row: 1)

        sample.connect(camera, "outputTexturePort", to: face, "inputImage")
        sample.connect(camera, "outputTexturePort", to: backdrop, "inputImage")
        KeypointOverlay.addDots(sample, from: face, pointArrays: pointArrays, radius: 0.01, firstColumn: 2)

        sample.note(introduction, .left)
        sample.note(KeypointOverlay.pipelineNote, .right)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Face Tracking

    **Find a Face** (*Face Pose Analysis*) looks at each camera frame, finds a face, and gives you lists of points: one for each eye, the nose, the lips, and so on.

    It all happens on your Mac. Nothing is sent anywhere.

    ### Points in units

    The points come in **units**, where the middle is 0 and the left and right edges of the picture are -1 and 1. That's why **Backdrop** is **2** wide: the points and the picture line up exactly.

    ### Render order

    The dots must land *on top* of the camera. **Backdrop** draws first with *Write Depth* off, and **Dots** draws after, with *Render Order* 1.

    \(CameraAndImageProcessing.cameraHelp)
    """

    static let tryThis = """
    ### Try this

    1. Change **Dot Size** and **Dot Color**.
    2. Hide the camera: switch off **Backdrop**'s *Visible*. Just you, in dots.
    3. Draw only the lips: wire **Find a Face**'s *Outer Lips* straight into **All X, All Y**.
    4. Find the middle of one eye: put an **Array First Value** on *Left Pupil* and attach something to it.
    """
}
