import Fabric
import simd

/// The same backwards wire, through a kaleidoscope: mirrors of mirrors.
@MainActor
enum KaleidoscopeLoop: SampleLesson
{
    static let fileName = "06 - Kaleidoscope Loop.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let picture = VideoFeedback.addDancingDots(sample, column: 1, row: 0)

        let mixer = sample.addImageEffect("EffectsTwoChannel/Mix/Lighten.metal", column: 2, row: 0, named: "Mixer")
        sample.set(mixer, "Amount", to: Float(1.0))
        let mirrors = sample.addImageEffect("Effects/Tile/Kaliedoscope.metal", column: 3, row: 1, named: "Mirrors")
        sample.set(mirrors, "Segment Count", to: Float(6.0))
        let color = sample.addImageEffect("Effects/ColorAdjust/Hue.metal", column: 4, row: 1, named: "Shift the Colors")
        sample.set(color, "Hue", to: Float(0.01))

        let bigger = sample.add(DeferredSubgraphNode(context: context), column: 5, row: 1, named: "A Little Bigger")
        let inlets = VideoFeedback.addLastFrame(sample, inside: bigger)
        VideoFeedback.addKnobs(sample, for: inlets, memory: 0.97, zoom: 1.025, turn: 0.5, column: 4, row: 2)

        let spin = sample.add(NumberLFONode(context: context), column: 1, row: 2, named: "Slow Loop")
        sample.set(spin, "inputWaveform", to: "Sawtooth Up")
        sample.set(spin, "inputPeriod", to: Float(24.0))
        let phase = sample.add(NumberRemapNode(context: context), column: 2, row: 2, named: "0–1 to One Turn")
        sample.set(phase, "inputNewMaxNumber", to: Float.pi * 2.0)

        sample.connect(picture, "outputColorTexture", to: mixer, "Image")
        sample.connect(mixer, "outputImage0", to: mirrors, "Image")
        sample.connect(spin, "outputValue", to: phase, "inputNumber")
        sample.connect(phase, "outputNumber", to: mirrors, "Phase")
        sample.connect(mirrors, "outputImage0", to: color, "Image")
        sample.connect(sample.port(color, "outputImage0"), to: inlets.lastFrame)
        sample.connect(bigger, "outputColorTexture", to: mixer, "Image 2")

        let screen = CameraAndImageProcessing.addScreen(sample, column: 6, row: 0)
        sample.connect(mixer, "outputImage0", to: screen, "inputImage")

        sample.publishControl(mirrors, "Segment Count", as: "Mirror Count")
        sample.publishControl(spin, "inputPeriod", as: "Seconds per Turn")
        sample.publishControl(color, "Hue", as: "Color Shift per Frame")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Kaleidoscope Loop

    If you haven't seen *Video Feedback* yet, start there. That loop went through a scene. This one goes through a **mixer**.

    **Mixer → Mirrors → Shift the Colors → A Little Bigger → back to the Mixer.**

    The Mixer (*Lighten*) takes the new picture and last frame's, and keeps whichever is brighter at each spot. 

    **A Little Bigger** is the trick from *Video Feedback*: last frame on a wall, hung slightly bigger and darker.

    ### Mirrors of mirrors

    A kaleidoscope cuts the picture into slices and mirrors one slice all the way round. Do that once and you get a star. Feed the star back in and it gets mirrored *again*, then again.

    All of this comes from **three small dots**. Nobody drew the pattern. The loop did.

    ### Where to put things

    - **Before** the Mixer: it happens once, to the new picture.
    - **Inside** the loop: it happens again and again, and piles up.
    - **After** the Mixer, on the way to the **Screen**: it happens once, to the result, and isn't remembered.

    That choice matters more than which effect you use.
    """

    static let tryThis = """
    ### Try this

    1. Change **Mirror Count** to **3**, then **12**.
    2. Set **Zoom per Frame** to **0.97**. The stars fall inwards.
    3. Swap the *Lighten* mixer for a **Difference**. It flickers and glows in ways nobody can predict.
    4. Put a **Displace** inside the loop, with a noise generator as its second image.
    5. Wire an **Audio Spectrum** value into **Memory**, so the pattern blooms with the music.
    """
}
