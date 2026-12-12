import Fabric
import simd

/// Lesson 06: the same input, raw and smoothed, side by side.
@MainActor
enum InputSmoothingAndFiltering: SampleLesson
{
    static let fileName = "06 - Input Smoothing and Filtering.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let cursor = sample.add(CursorNode(context: context), column: 0, row: 0, named: "Mouse")
        let mouseApart = sample.add(DecomposeVectorNode(context: context, strategy: VectorType.float2), column: 1, row: 0, named: "Mouse X and Y")

        // Top row: raw, straight from the mouse
        let rawSpot = sample.add(ComposeVectorNode(context: context, strategy: VectorType.float3), column: 3, row: 0, named: "Raw Spot")

        let rawLook = sample.add(BasicColorMaterialNode(context: context), column: 4, row: 0, named: "Raw Look")
        sample.set(rawLook, "inputColor", to: simd_float4(1.0, 0.35, 0.3, 1.0))

        let rawDot = sample.add(MeshNode(context: context), column: 5, row: 0, named: "Raw Dot")

        // Lower rows: through a spring, one per axis, both set by the same two knobs
        let smoothing = sample.add(PassThroughNode<Float>(context: context), column: 1, row: 1, named: "Smoothing")
        sample.set(smoothing, "input", to: Float(0.7))

        let damping = sample.add(PassThroughNode<Float>(context: context), column: 1, row: 2, named: "Damping")
        sample.set(damping, "input", to: Float(0.3))

        let smoothX = sample.add(NumberSmoothNode(context: context, strategy: SmoothFilterMode.spring), column: 2, row: 1, named: "Smooth X")
        let smoothY = sample.add(NumberSmoothNode(context: context, strategy: SmoothFilterMode.spring), column: 2, row: 2, named: "Smooth Y")

        let smoothSpot = sample.add(ComposeVectorNode(context: context, strategy: VectorType.float3), column: 3, row: 1, named: "Smooth Spot")

        let smoothLook = sample.add(BasicColorMaterialNode(context: context), column: 4, row: 1, named: "Smooth Look")
        sample.set(smoothLook, "inputColor", to: simd_float4(0.3, 0.65, 1.0, 1.0))

        let dotGeometry = sample.add(SphereGeometryNode(context: context), column: 4, row: 2)
        sample.set(dotGeometry, "inputRadius", to: Float(0.12))

        let smoothDot = sample.add(MeshNode(context: context), column: 5, row: 1, named: "Smooth Dot")

        sample.connect(cursor.outputCursorPositionInFabricUnits, to: sample.port(mouseApart, "inputVector"))

        sample.connect(mouseApart, "outputComponent0", to: rawSpot, "inputComponent0")
        sample.connect(mouseApart, "outputComponent1", to: rawSpot, "inputComponent1")
        sample.connect(rawSpot, "outputVector", to: rawDot, "inputPosition")

        sample.connect(mouseApart, "outputComponent0", to: smoothX, "inputNumber")
        sample.connect(mouseApart, "outputComponent1", to: smoothY, "inputNumber")
        for spring in [smoothX, smoothY]
        {
            sample.connect(smoothing, "output", to: spring, "inputSmoothing")
            sample.connect(damping, "output", to: spring, "inputDamping")
        }
        sample.connect(smoothX, "outputNumber", to: smoothSpot, "inputComponent0")
        sample.connect(smoothY, "outputNumber", to: smoothSpot, "inputComponent1")
        sample.connect(smoothSpot, "outputVector", to: smoothDot, "inputPosition")

        sample.connect(dotGeometry, "outputGeometry", to: rawDot, "inputGeometry")
        sample.connect(rawLook, "outputMaterial", to: rawDot, "inputMaterial")
        sample.connect(dotGeometry, "outputGeometry", to: smoothDot, "inputGeometry")
        sample.connect(smoothLook, "outputMaterial", to: smoothDot, "inputMaterial")

        sample.publishControl(smoothing, "input", as: "Smoothing")
        sample.publishControl(damping, "input", as: "Damping")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # 06 · Smoothing: From Robotic to Alive

    Move your mouse over the output window. Two dots follow it:

    - The **red dot** is wired straight to the mouse. It's exact, instant, and a little robotic.
    - The **blue dot** goes through two **Smooth** nodes first. It lags, swings and settles, like it has weight.

    Same input, one extra node, a completely different feel.

    ### Why bother?

    Your mouse is a calm, clean input. Most live inputs aren't:

    - Hand and face tracking shakes a little on every frame.
    - Sound levels jump around.
    - Sensors and controllers are noisy.

    Wire those straight into visuals and everything jitters. A Smooth node in between calms it down.

    ### One Smooth per number

    Smooth works on single numbers, so we take the mouse apart into X and Y (lesson 02's *Decompose*), smooth each one, and put them back together (*Compose*).

    Two knobs, **Smoothing** and **Damping**, feed *both* Smooth nodes, so X and Y always feel the same. One wire can go to as many inputs as you like.

    ### Smooth has moods

    Pick one in the node's **Settings**:

    - **Spring** (used here) has momentum, so it overshoots and wobbles. *Damping* controls the wobble.
    - **One Euro** is made for tracking data: smooth when you're still, quick when you move fast.
    - **Exponential** is a plain, steady ease.
    - **Slew** glides at a constant speed.
    """

    static let tryThis = """
    ### Try this

    1. Flick the mouse fast across the window and stop. Watch the blue dot overshoot and settle.
    2. In the Inspector's **Published** section, set **Damping** to **0.05**: very bouncy. Then **0.9**: slow and heavy.
    3. Set **Smoothing** to **0.1**. The blue dot almost catches the red one.
    4. Smooth only one axis: wire **Mouse X and Y**'s *Y* straight into **Smooth Spot**'s *Y*. Now it's smooth side to side but snappy up and down.
    5. Select a Smooth node, switch on **Settings** in the Inspector, and try **One Euro**.
    """
}
