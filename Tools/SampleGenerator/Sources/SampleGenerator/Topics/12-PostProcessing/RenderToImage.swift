import Fabric
import simd

/// The 3D Scene sample drawn into a picture, with its depth used to blur what's out of focus.
/// From the older "5b - Render to Image".
@MainActor
enum RenderToImage: SampleLesson
{
    static let fileName = "01 - Render to Image.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let picture = sample.add(DeferredSubgraphNode(context: context), column: 0, row: 0, named: "Scene as a Picture")
        _ = ThreeDimensionalScene.addScene(sample, inside: picture)

        let lens = sample.add(DepthOfFieldNode(context: context), column: 1, row: 0, named: "Camera Lens")
        sample.set(lens, "inputFocusDistance", to: Float(5.6))
        sample.set(lens, "inputFocusRange", to: Float(1.2))
        sample.set(lens, "inputMaxBlurRadius", to: Float(9.0))
        sample.set(lens, "inputResolutionScale", to: Float(1.0))

        let screen = CameraAndImageProcessing.addScreen(sample, column: 2, row: 0)

        sample.connect(picture, "outputColorTexture", to: lens, "inputImage")
        sample.connect(picture, "outputDepthTexture", to: lens, "inputDepthImage")
        sample.connect(lens, "outputImage", to: screen, "inputImage")

        sample.publishControl(lens, "inputFocusDistance", as: "Focus Distance")
        sample.publishControl(lens, "inputFocusRange", as: "Focus Range")
        sample.publishControl(lens, "inputMaxBlurRadius", as: "Blur Amount")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)
        sample.note(insideNote, .above, inside: picture)

        return sample
    }

    static let introduction = """
    # Render to Image

    Normally a scene goes straight to the screen. Here it goes into a **picture** first. Once it's a picture, every image effect in Fabric works on it. That's **post-processing**: the last polish on films and games.

    ### Two pictures, not one

    **Scene as a Picture** is a *Render To Image and Depth*. It's a Sub Graph with *3D Scene* inside, and it gives back:

    - **Color Texture**: what the camera sees.
    - **Depth Texture**: how far away each pixel is.

    ### Faking a real lens

    A real camera can only focus at one distance. Nearer and farther things go soft. **Camera Lens** (*Depth Of Field*) does the same: it checks each pixel's depth, and blurs the ones outside the focus range.

    **Focus Distance** is measured from the camera, in the scene's units.

    ### How big?

    *Width* and *Height* on **Scene as a Picture** set how many pixels it draws. More is sharper and slower.
    """

    static let tryThis = """
    ### Try this

    1. Slide **Focus Distance** from **4** to **9** and watch the focus travel from front to back.
    2. Set **Blur Amount** to **0** to see the scene untouched.
    3. Make it look filmed: add a **Vignette** and a **Cine Grain** before **Screen**.
    4. Set the scene's *Width* to **160** and *Height* to **90** for instant retro.
    5. Wire *Color Texture* into **two** Image Meshes. One scene, two screens.
    """

    static let insideNote = """
    ### Inside Scene as a Picture

    This is *3D Scene*, node for node. Only where it's drawn has changed.
    """
}
