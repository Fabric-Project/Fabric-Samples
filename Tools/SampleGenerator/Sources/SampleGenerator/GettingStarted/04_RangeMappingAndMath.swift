import Fabric
import simd

/// Lesson 04: squeeze a raw input into 0 to 1, clamp it, then stretch it into
/// whatever range each visual property wants.
@MainActor
enum RangeMappingAndMath: SampleLesson
{
    static let fileName = "04 - Range Mapping and Math.fabric"

    /// A cosine rainbow: 0 to 1 walks red, green, blue and back to red.
    static let rainbowExpression = "in hue: float; out color = vec4(0.5 + 0.5 * cos(6.28318 * hue), 0.5 + 0.5 * cos(6.28318 * (hue - 0.333)), 0.5 + 0.5 * cos(6.28318 * (hue - 0.667)), 1.0)"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        // Raw input, made safe
        let cursor = sample.add(CursorNode(context: context), column: 0, row: 1, named: "Mouse")

        let mouseApart = sample.add(DecomposeVectorNode(context: context, strategy: VectorType.float2), column: 1, row: 1, named: "Mouse X and Y")

        let normalize = sample.add(NumberRemapNode(context: context), column: 2, row: 1, named: "Mouse X to 0–1")
        sample.set(normalize, "inputMinNumber", to: Float(-1.0))
        sample.set(normalize, "inputMaxNumber", to: Float(1.0))
        sample.set(normalize, "inputNewMinNumber", to: Float(0.0))
        sample.set(normalize, "inputNewMaxNumber", to: Float(1.0))

        let safety = sample.add(NumberClampNode(context: context), column: 3, row: 1, named: "Keep X 0–1")
        sample.set(safety, "inputMinNumber", to: Float(0.0))
        sample.set(safety, "inputMaxNumber", to: Float(1.0))

        // The same recipe for Y. The window is wider than it is tall, so Y only reaches about ±0.5.
        let normalizeY = sample.add(NumberRemapNode(context: context), column: 2, row: 0, named: "Mouse Y to 0–1")
        sample.set(normalizeY, "inputMinNumber", to: Float(-0.5))
        sample.set(normalizeY, "inputMaxNumber", to: Float(0.5))
        sample.set(normalizeY, "inputNewMinNumber", to: Float(0.0))
        sample.set(normalizeY, "inputNewMaxNumber", to: Float(1.0))

        let safetyY = sample.add(NumberClampNode(context: context), column: 3, row: 0, named: "Keep Y 0–1")
        sample.set(safetyY, "inputMinNumber", to: Float(0.0))
        sample.set(safetyY, "inputMaxNumber", to: Float(1.0))

        // Y branch: light brightness, 0.2 to 2.5
        let lightRange = sample.add(NumberRemapNode(context: context), column: 4, row: 0, named: "0–1 to Brightness")
        sample.set(lightRange, "inputNewMinNumber", to: Float(0.2))
        sample.set(lightRange, "inputNewMaxNumber", to: Float(2.5))

        let light = sample.add(DirectionalLightNode(context: context), column: 5, row: 0, named: "Light")
        sample.set(light, "inputPosition", to: simd_float3(1.0, 2.0, 4.0))

        // X branch 1: rotation, 0 to 360 degrees
        let turnRange = sample.add(NumberRemapNode(context: context), column: 4, row: 1, named: "0–1 to Degrees")
        sample.set(turnRange, "inputNewMinNumber", to: Float(0.0))
        sample.set(turnRange, "inputNewMaxNumber", to: Float(360.0))

        let turn = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 5, row: 1, named: "Turn")
        sample.set(turn, "inputX", to: Float(25.0))

        // X branch 2: color, around the rainbow
        let rainbow = sample.add(MathExpressionNode(context: context, expression: rainbowExpression), column: 4, row: 2, named: "0–1 to Rainbow")

        let look = sample.add(BasicDiffuseMaterialNode(context: context), column: 5, row: 2, named: "Box Look")

        let boxGeometry = sample.add(BoxGeometryNode(context: context), column: 5, row: 3)
        sample.set(boxGeometry, "inputWidthParam", to: Float(0.7))
        sample.set(boxGeometry, "inputHeightParam", to: Float(0.7))
        sample.set(boxGeometry, "inputDepthParam", to: Float(0.7))

        let box = sample.add(MeshNode(context: context), column: 6, row: 1, named: "Box")

        sample.connect(cursor.outputCursorPositionInFabricUnits, to: sample.port(mouseApart, "inputVector"))
        sample.connect(mouseApart, "outputComponent0", to: normalize, "inputNumber")
        sample.connect(normalize, "outputNumber", to: safety, "inputNumber")
        sample.connect(mouseApart, "outputComponent1", to: normalizeY, "inputNumber")
        sample.connect(normalizeY, "outputNumber", to: safetyY, "inputNumber")

        sample.connect(safetyY, "outputNumber", to: lightRange, "inputNumber")
        sample.connect(lightRange, "outputNumber", to: light, "inputIntensity")

        sample.connect(safety, "outputNumber", to: turnRange, "inputNumber")
        sample.connect(turnRange, "outputNumber", to: turn, "inputY")
        sample.connect(turn, "outputOrientation", to: box, "inputOrientation")

        sample.connect(safety, "outputNumber", to: rainbow, "hue")
        sample.connect(rainbow, "color", to: look, "inputColor")

        sample.connect(boxGeometry, "outputGeometry", to: box, "inputGeometry")
        sample.connect(look, "outputMaterial", to: box, "inputMaterial")

        sample.publishControl(lightRange, "inputNewMinNumber", as: "Dimmest")
        sample.publishControl(lightRange, "inputNewMaxNumber", as: "Brightest")
        sample.publishControl(turnRange, "inputNewMaxNumber", as: "Most Turn")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # 04 · Remap: Turning Numbers Into Useful Numbers

    Inputs rarely give you the numbers you need.

    - The mouse gives about **-1 to 1** across the window, and about **-0.5 to 0.5** up and down (the window is wider than it is tall).
    - A light looks good from **0.2 to 2.5** brightness.
    - A full turn is **0 to 360** degrees.
    - A color's hue goes **0 to 1** around the rainbow.

    So we don't wire raw inputs straight into visuals. We **translate** them first.

    ### The recipe

    The mouse has two directions, and each gets the same three steps:

    1. **Squeeze it into 0 to 1.** *Mouse X to 0–1* (a **Remap**) turns -1…1 into 0…1: left edge is 0, right edge is 1. *Mouse Y to 0–1* does the same from bottom to top.
    2. **Put on a safety belt.** *Keep X 0–1* and *Keep Y 0–1* (**Clamps**) make sure the numbers never go below 0 or above 1, even if the mouse leaves the window.
    3. **Stretch it to fit.** Each branch has its own Remap that turns 0…1 into exactly the range its property wants.

    **Up and down** (Y, top row) sets the light's brightness. **Left and right** (X, middle row) turns the box *and* walks its color around the rainbow.

    ### Why 0 to 1 in the middle?

    0 to 1 is the universal plug. Once a value is 0 to 1, you can swap where it comes from (mouse, music, a hand tracker, a timer) without touching anything after it.

    ### Reading a Remap

    *Input Min / Max* is the range coming in. *Output Min / Max* is the range going out. A value halfway through the input lands halfway through the output.

    Switch on its **Clamp** setting and the output never leaves its range either.

    ### The rainbow

    *0–1 to Rainbow* is a **Math Expression**: you type a formula and Fabric turns it into a node. This one runs three wavy curves, one each for red, green and blue, so 0 to 1 walks around the rainbow. You don't need to understand it yet, just enjoy it!
    """

    static let tryThis = """
    ### Try this

    1. Move the mouse left and right over the output window: the box turns and changes color, both from one number. Move it up and down: the light gets brighter and dimmer.
    2. In the Inspector's **Published** section, set **Most Turn** to **90**. Now the full width of the window only turns the box a quarter turn. (It's *0–1 to Degrees*'s *Output Max*.)
    3. Swap a range around: set **Dimmest** to **2.5** and **Brightest** to **0.2**. Now it's brightest at the bottom.
    4. Feel the danger: wire **Mouse X and Y**'s *Y* straight into the Light's *Intensity*. Move down and the light goes negative and the box turns black. That's why we remap and clamp!
    """
}
