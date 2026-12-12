import Fabric
import simd

/// Lesson 05: one press, many feelings. A mouse press starts five Tweens at
/// once, all with the same duration but each with its own easing, so five
/// balls leave together, travel differently, and land together.
/// The lane layout follows the older Animation Easing sample.
@MainActor
enum TimeEasingAndTweening: SampleLesson
{
    static let fileName = "05 - Time, Easing and Tweening.fabric"

    /// One lane per easing: its curve, its ball's height, its ball's color.
    static let easingLanes: [(easing: String, height: Float, color: simd_float4)] = [
        ("Linear", 0.6, simd_float4(1.0, 1.0, 1.0, 1.0)),
        ("Smoothstep", 0.3, simd_float4(0.0, 1.0, 1.0, 1.0)),
        ("Cubic", 0.0, simd_float4(1.0, 0.0, 1.0, 1.0)),
        ("Out Bounce", -0.3, simd_float4(1.0, 1.0, 0.0, 1.0)),
        ("Out Elastic", -0.6, simd_float4(1.0, 0.45, 0.2, 1.0)),
    ]

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        // The trigger: hold the mouse button and Tap is 1, let go and it's 0
        let cursor = sample.add(CursorNode(context: context), column: 0, row: 1, named: "Mouse")

        // One duration for every lane, so they all land at the same moment
        let seconds = sample.add(PassThroughNode<Float>(context: context), column: 0, row: 2, named: "Seconds")
        sample.set(seconds, "input", to: Float(1.5))

        let ballGeometry = sample.add(SphereGeometryNode(context: context), column: 4, row: easingLanes.count)
        sample.set(ballGeometry, "inputRadius", to: Float(0.075))

        // Five lanes: the same press, the same duration, five easings
        for (row, lane) in easingLanes.enumerated()
        {
            let tween = sample.add(TweenNode(context: context, portType: .Float), column: 1, row: row, named: lane.easing)
            sample.set(tween, "inputEasing", to: lane.easing)

            let laneInput = addBallLane(sample, height: lane.height, color: lane.color, row: row, geometry: ballGeometry)

            // Tap is on/off. Into a number input it becomes 1 or 0: lesson 02's automatic conversion.
            sample.connect(cursor.outputTap, to: sample.port(tween, "inputTarget"))
            sample.connect(seconds, "output", to: tween, "inputDuration")
            sample.connect(tween, "outputValue", to: laneInput, "inputNumber")

            sample.publishControl(tween, "inputEasing", as: "Easing \(row + 1)")
        }

        sample.publishControl(seconds, "input", as: "Seconds")

        sample.note(introduction, .left)
        sample.note(tryThis, .left)
        sample.note(easingNote, .right)

        return sample
    }

    /// 0 to 1 becomes left edge to right edge at a fixed height, drawn as a
    /// ball. Returns the Remap whose Number input the lane is driven through.
    static func addBallLane(_ sample: SampleBuilder, height: Float, color: simd_float4, firstColumn: Int = 2, row: Int, geometry: Node) -> NumberRemapNode
    {
        let context = sample.context

        let across = sample.add(NumberRemapNode(context: context), column: firstColumn, row: row, named: "0–1 to Across")
        sample.set(across, "inputNewMinNumber", to: Float(-0.9))
        sample.set(across, "inputNewMaxNumber", to: Float(0.9))

        let spot = sample.add(ComposeVectorNode(context: context, strategy: VectorType.float3), column: firstColumn + 1, row: row, named: "Spot")
        sample.set(spot, "inputComponent1", to: height)

        let look = sample.add(BasicColorMaterialNode(context: context), column: firstColumn + 2, row: row, named: "Look")
        sample.set(look, "inputColor", to: color)

        let ball = sample.add(MeshNode(context: context), column: firstColumn + 3, row: row, named: "Ball")

        sample.connect(across, "outputNumber", to: spot, "inputComponent0")
        sample.connect(spot, "outputVector", to: ball, "inputPosition")
        sample.connect(look, "outputMaterial", to: ball, "inputMaterial")
        sample.connect(geometry, "outputGeometry", to: ball, "inputGeometry")

        return across
    }

    static let introduction = """
    # 05 · Time, Easing and Tweening

    **Click and hold** on the output window. Five balls race across. **Let go** and they race back.

    Each lane reads left to right:

    **a Tween from 0 to 1 → stretch it across the screen → build a position → the ball.**

    The last steps are the same in every lane. Only the Tween's *Easing* differs, and that's the lesson: easing decides *how* something moves.

    ### One trigger

    The Mouse's **Tap** is 1 while the button is down and 0 when it's up. All five Tweens watch it.

    A **Tween** waits for its *Target* to change, then glides from where it is to the new target over *Duration* seconds. Every Tween here gets the same Duration from **Seconds**, so all five leave at the same moment and land at the same moment.

    ### Behind the scenes

    Fabric redraws the screen many times a second. Each time, it asks every node for a fresh answer, and each Tween's answer is a little further along. That's all animation is.
    """

    static let easingNote = """
    ### Easing: the personality of a move

    Halfway through the time, a Linear ball is halfway across. The others aren't: easing bends time, so each ball is somewhere different at each moment, though all start and finish together.

    - **Linear** (white): constant speed. Robotic.
    - **Smoothstep** (cyan): eases in and out. Natural.
    - **Cubic** (pink): a stronger ease. Dramatic.
    - **Out Bounce** (yellow): lands like a dropped ball.
    - **Out Elastic** (orange): overshoots and wobbles into place like a spring.

    Good for: buttons, reveals, anything triggered.
    """

    static let tryThis = """
    ### Try this

    1. Click and hold, then let go halfway through. Every ball turns around from wherever it is.
    2. In the Inspector's **Published** section, change **Easing 1** to *In Back*: it pulls back before it leaves.
    3. Set **Seconds** to **0.4** for a sprint, or **4** for a stroll. All five keep in step.
    4. Want it to loop on its own instead? Add an **LFO** set to *Sawtooth Up*, and an **Easing** node for each lane: the LFO's *Value* goes into each Easing's *Progress*. Easing reshapes a 0 to 1 that something else drives; a Tween makes its own when something happens.
    """
}
