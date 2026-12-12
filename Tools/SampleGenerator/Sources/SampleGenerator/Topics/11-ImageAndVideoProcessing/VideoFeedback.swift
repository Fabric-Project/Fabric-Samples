import Fabric
import simd

/// A scene that contains its own last frame, a little bigger and turned: the
/// camera-pointed-at-its-own-screen trick, made from one wire going backwards.
@MainActor
enum VideoFeedback: SampleLesson
{
    static let fileName = "05 - Video Feedback.fabric"

    /// What a scene made by `addLastFrame` takes from outside.
    struct LastFrameInlets
    {
        let lastFrame: Fabric.Port
        let memory: Fabric.Port
        let zoom: Fabric.Port
        let turn: Fabric.Port
    }

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let picture = addDancingDots(sample, column: 1, row: 0)
        let inlets = addLastFrame(sample, inside: picture)

        // The loop: the picture's own output goes back in as its Last Frame
        let color = sample.addImageEffect("Effects/ColorAdjust/Hue.metal", column: 2, row: 1, named: "Shift the Colors")
        sample.set(color, "Hue", to: Float(0.004))
        sample.connect(picture, "outputColorTexture", to: color, "Image")
        sample.connect(sample.port(color, "outputImage0"), to: inlets.lastFrame)

        let screen = CameraAndImageProcessing.addScreen(sample, column: 2, row: 0)
        sample.connect(picture, "outputColorTexture", to: screen, "inputImage")

        addKnobs(sample, for: inlets, memory: 0.97, zoom: 1.02, turn: 0.6, column: 0, row: 0)
        sample.publishControl(color, "Hue", as: "Color Shift per Frame")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)
        sample.note(insideNote, .above, inside: picture)

        return sample
    }

    /// The previous picture, hung where it fills the view, a little bigger, turned and darker. Returns the inlets it adds to `picture`.
    static func addLastFrame(_ sample: SampleBuilder, inside picture: SubgraphNode) -> LastFrameInlets
    {
        let context = sample.context
        let size = sample.addMathExpression("vec3(zoom, zoom, 1)", column: 2, row: 3, named: "A Little Bigger", inside: picture)
        let turn = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 2, row: 4, named: "A Little Turned", inside: picture)
        let fade = sample.addMathExpression("vec4(memory, memory, memory, 1)", column: 2, row: 5, named: "A Little Darker", inside: picture)
        let wall = sample.addRegisteredNode(listedAs: "Image Mesh", column: 3, row: 3, named: "Last Frame", inside: picture)
        sample.set(wall, "inputSize", to: Float(2.0))
        sample.set(wall, "inputSizingDimension", to: "Height")
        sample.set(wall, "inputBlending", to: "Disabled")
        sample.set(wall, "inputWriteDepth", to: false)
        sample.set(wall, "inputRenderOrder", to: -1)
        sample.connect(size, "result", to: wall, "inputScale")
        sample.connect(turn, "outputOrientation", to: wall, "inputOrientation")
        sample.connect(fade, "result", to: wall, "inputColor")

        return LastFrameInlets(
            lastFrame: sample.publish(wall, "inputImage", as: "Last Frame", from: picture),
            memory: sample.publish(fade, "memory", as: "Memory", from: picture),
            zoom: sample.publish(size, "zoom", as: "Zoom per Frame", from: picture),
            turn: sample.publish(turn, "inputZ", as: "Turn per Frame", from: picture)
        )
    }

    /// Three published numbers, each feeding the inlet of the same name.
    static func addKnobs(_ sample: SampleBuilder, for inlets: LastFrameInlets, memory: Float, zoom: Float, turn: Float, column: Int, row: Int)
    {
        let knobs = [("Memory", memory, inlets.memory), ("Zoom per Frame", zoom, inlets.zoom), ("Turn per Frame", turn, inlets.turn)]
        for (index, (name, value, inlet)) in knobs.enumerated()
        {
            let number = sample.add(PassThroughNode<Float>(context: sample.context), column: column, row: row + index, named: name)
            sample.set(number, "input", to: value)
            sample.connect(sample.port(number, "output"), to: inlet)
            sample.publishControl(number, "input", as: name)
        }
    }

    /// A Render To Image holding three dots that loop around on black. Both feedback samples start from it.
    static func addDancingDots(_ sample: SampleBuilder, column: Int, row: Int) -> DeferredSubgraphNode
    {
        let context = sample.context
        let picture = sample.add(DeferredSubgraphNode(context: context), column: column, row: row, named: "Today's Picture")

        let clock = sample.addClock(rate: 1.0, column: 0, row: 0, named: "Clock", inside: picture)
        let shape = sample.addSphere(radius: 0.07, column: 2, row: 6, named: "Dot Shape", inside: picture)
        let dots: [(name: String, path: String, color: simd_float4)] = [
            ("Orange", "vec3(sin(time * 1.7) * 0.7, cos(time * 2.3) * 0.5, 0)", SampleColors.orange),
            ("Pink", "vec3(sin(time * 2.6) * 0.3, cos(time * 1.1) * 0.35, 0)", SampleColors.pink),
            ("Blue", "vec3(cos(time * 1.3) * 0.5, sin(time * 2.9) * 0.6, 0)", SampleColors.blue),
        ]
        for (index, dot) in dots.enumerated()
        {
            let path = sample.addMathExpression(dot.path, column: 1, row: index, named: "\(dot.name) Path", inside: picture)
            let look = sample.addColorMaterial(dot.color, column: 2, row: index, named: "\(dot.name) Look", inside: picture)
            let mesh = sample.addMesh(shape, look, column: 3, row: index, named: "\(dot.name) Dot", inside: picture)
            sample.connect(clock, "outputNumber", to: path, "time")
            sample.connect(path, "result", to: mesh, "inputPosition")
        }
        return picture
    }

    static let introduction = """
    # Video Feedback

    Point a camera at the screen it's connected to, and you get an endless tunnel. This is the same trick, with no camera.

    ### One wire goes backwards

    1. **Today's Picture** is a small scene, drawn into an image: three dots moving about, with a picture hanging behind them.
    2. Its **Color Texture** goes to the **Screen**, and also through **Shift the Colors**…
    3. …and **back into Today's Picture**, as the picture that hangs behind the dots.

    Isn't that a circle? How can something be inside itself? It can't, in one frame. So Fabric hands over the picture from **the frame before**. You don't need a special node. Just make the wire.

    ### Small changes pile up

    Each frame, the old picture is hung 2% bigger and turned by about half a degree. But the same picture goes round again and again, 60 times a second. After one second it has been made bigger 60 times!

    ### Memory

    **Memory** is how bright the old picture stays on each trip. At **0.97** it loses 3%. At **1** nothing ever fades.
    """

    static let tryThis = """
    ### Try this

    Tiny numbers make a big difference here.

    1. Set **Zoom per Frame** to **0.98**. Now it falls *into* the middle.
    2. Set **Memory** to **1**, then to **0.8**.
    3. Set **Turn per Frame** to **45**.
    4. Set **Color Shift per Frame** to **0.05** for rainbows.
    5. Put a *Gaussian Blur* after **Shift the Colors**. Things melt like smoke.
    6. Look inside **Today's Picture** and give **Last Frame** a *Position*. Now it drifts like wind.
    """

    static let insideNote = """
    ### Inside Today's Picture

    **Last Frame** is an *Image Mesh*, exactly big enough to fill the view. *Render Order* -1 draws it first, so the dots land on top.

    Nothing in here knows it's a loop. It's just a picture on a wall.
    """
}
