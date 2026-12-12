import Fabric
import simd

/// Two generated pictures and every blend mode, with no camera or file needed.
@MainActor
enum BlendingTwoImages: SampleLesson
{
    static let fileName = "03 - Blending Two Images.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let card = sample.add(TestCardProviderNode(context: context), column: 1, row: 0, named: "Bottom Picture")

        let clock = sample.add(CurrentTimeNode(context: context), column: 0, row: 1, named: "Clock")
        let cells = sample.addImageEffect("Effects/Generator/Voronoi Cells Noise.metal", column: 1, row: 1, named: "Top Picture")
        sample.set(cells, "Width", to: 1920)
        sample.set(cells, "Height", to: 1080)
        sample.set(cells, "Color", to: true)
        sample.set(cells, "Cellular Jitter", to: Float(1.0))
        sample.set(cells, "Coordinate Transform", to: scaling(by: 6.0))

        let blend = sample.addRegisteredNode(listedAs: "Blend", column: 2, row: 0, named: "Blend")
        sample.set(blend, "Mode", to: "Multiply")
        sample.set(blend, "Amount", to: Float(1.0))

        let screen = CameraAndImageProcessing.addScreen(sample, column: 3, row: 0)

        sample.connect(clock, "outputNumber", to: cells, "Time")
        sample.connect(card, "outputTexturePort", to: blend, "Image")
        sample.connect(cells, "outputImage0", to: blend, "Image 2")
        sample.connect(blend, "outputImage0", to: screen, "inputImage")

        sample.publishControl(blend, "Mode", as: "Blend Mode")
        sample.publishControl(blend, "Amount", as: "Blend Amount")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    /// How many noise cells fit across: a generator's Coordinate Transform scales its picture.
    static func scaling(by factor: Float) -> simd_float4x4
    {
        simd_float4x4(diagonal: simd_float4(factor, factor, factor, 1.0))
    }

    static let introduction = """
    # Blending Two Images

    Two pictures go in, one comes out. The **Blend Mode** decides how they meet, spot by spot.

    Neither picture is a file. **Bottom Picture** is a *Test Card*, and **Top Picture** is a *noise* generator, drawn fresh every frame.

    ### The ones worth knowing

    - **Multiply** only ever makes things darker. White lets the other picture through; black stays black. Great for shadows and ink.
    - **Screen** is the opposite: only ever lighter. Black disappears. Great for light, smoke and sparks filmed on black.
    - **Overlay** does both: darks darker, lights lighter. Great for textures.
    - **Difference** shows only what's *not* the same. Two identical pictures give pure black.
    - **Additive** adds the light together. It glows, then blows out to white.

    **Blend Amount** fades between the bottom picture alone and the full effect.
    """

    static let tryThis = """
    ### Try this

    1. Go through every **Blend Mode** in the Inspector.
    2. Wire an **LFO** into **Blend**'s *Amount* to pulse the effect.
    3. Swap the two wires going into **Blend**. *Multiply* doesn't care which is on top. *Color Burn* does.
    4. Replace **Bottom Picture** with a **Camera Provider**, and set the mode to *Screen*.
    5. Wire one picture into *both* inputs and pick *Difference*. Black! Now put a **Wobble** on one of them.
    """
}
