import Fabric
import simd

/// A loop that goes 0 to 1 forever, reshaped four ways. The Getting Started
/// easing lesson is triggered by a press; this one never stops.
/// From the older "2b - Animation Easing".
@MainActor
enum AnimationEasing: SampleLesson
{
    static let fileName = "02 - Animation Easing.fabric"

    static let easingLanes: [(easing: String, height: Float, color: simd_float4)] = [
        ("Linear", 0.6, simd_float4(1.0, 1.0, 1.0, 1.0)),
        ("Smoothstep", 0.2, simd_float4(0.0, 1.0, 1.0, 1.0)),
        ("Cubic", -0.2, simd_float4(1.0, 0.0, 1.0, 1.0)),
        ("Out Bounce", -0.6, simd_float4(1.0, 1.0, 0.0, 1.0)),
    ]

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let clock = sample.add(NumberIntegralNode(context: context), column: 0, row: 0, named: "Clock")
        sample.set(clock, "inputNumber", to: Float(0.5))

        let loop = sample.add(NumberBinaryOperator(context: context), column: 1, row: 0, named: "Loop 0 to 1")
        sample.set(loop, "inputParam", to: "Modulo")
        sample.set(loop, "inputNumber2", to: Float(1.0))
        sample.connect(clock, "outputNumber", to: loop, "inputNumber1")

        let ballGeometry = sample.addSphere(radius: 0.075, column: 5, row: easingLanes.count, named: "Ball Shape")

        for (row, lane) in easingLanes.enumerated()
        {
            let easing = sample.add(EasingNode(context: context, portType: .Float), column: 2, row: row, named: lane.easing)
            sample.set(easing, "inputTo", to: Float(1.0))
            sample.set(easing, "inputEasing", to: lane.easing)

            let laneInput = TimeEasingAndTweening.addBallLane(sample, height: lane.height, color: lane.color, firstColumn: 3, row: row, geometry: ballGeometry)

            sample.connect(loop, "outputNumber", to: easing, "inputProgress")
            sample.connect(easing, "outputValue", to: laneInput, "inputNumber")
            sample.publishControl(easing, "inputEasing", as: "Easing \(row + 1)")
        }

        sample.publishControl(clock, "inputNumber", as: "Loops per Second")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Animation Easing

    Four balls cross the screen. They start together and finish together, but each one *feels* different on the way.

    ### Making a loop

    **Clock** counts up forever. **Loop 0 to 1** is a *Number Math* node set to **Modulo**, which keeps only what's left after dividing. Modulo 1 turns 0.9, 1.0, 1.1 into 0.9, 0.0, 0.1: a number that climbs from 0 to 1, then starts over.

    ### Bending time

    Every **Easing** node gets that same 0 to 1 as its *Progress*. Its curve decides how far along the ball is:

    - **Linear** (white) moves at one speed.
    - **Smoothstep** (cyan) starts and stops softly.
    - **Cubic** (pink) does the same, only more so.
    - **Out Bounce** (yellow) lands and bounces.

    > All four Meshes share one **Ball Shape**. Reusing geometry saves memory. Each has its own Color Material because each has its own color.

    ### Easing or Tween?

    Use **Easing** when something else already gives you a 0 to 1, like this loop. Use a **Tween** when something *happens* and you want to glide to a new value.
    """

    static let tryThis = """
    ### Try this

    1. Change **Loops per Second**.
    2. Give **Easing 1** a new curve: *In Back* pulls back before it leaves, *Out Elastic* wobbles into place.
    3. Make them go there *and back*: delete **Loop 0 to 1** and use an **LFO** set to *Triangle* in its place.
    """
}
