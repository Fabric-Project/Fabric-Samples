import Fabric
import simd

/// A pointer that never takes its tip off a moving ball.
@MainActor
enum LookAtAMovingObject: SampleLesson
{
    static let fileName = "02 - Look at a Moving Object.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let clock = sample.add(NumberIntegralNode(context: context), column: 0, row: 0, named: "Ball Speed")
        sample.set(clock, "inputNumber", to: Float(0.8))
        let ballSpot = sample.addMathExpression("vec3(cos(time) * 1.1, sin(time * 2) * 0.6, sin(time) * 0.8)", column: 1, row: 0, named: "Ball Spot")

        let pointerSpot = sample.add(PassThroughNode<simd_float3>(context: context), column: 1, row: 1, named: "Pointer Spot")
        let tipFirst = OrientationParts.addTipFirst(sample, column: 1, row: 2)
        let aim = OrientationParts.addAim(sample, column: 2, row: 1, named: "Look at the Ball")

        let ball = OrientationParts.addBall(sample, column: 4, row: 0)
        let shape = OrientationParts.addPointerShape(sample, radius: 0.16, height: 0.7, column: 3, row: 2)
        let look = sample.addPhysicalMaterial(OrientationParts.pointerColor, roughness: 0.4, column: 3, row: 3, named: "Pointer Look")
        let pointer = sample.addMesh(shape, look, column: 4, row: 2, named: "Pointer")
        _ = OrientationParts.addLight(sample, column: 4, row: 3)

        sample.connect(clock, "outputNumber", to: ballSpot, "time")
        sample.connect(ballSpot, "result", to: ball, "inputPosition")
        sample.connect(ballSpot, "result", to: aim, "inputTarget")
        sample.connect(pointerSpot, "output", to: aim, "inputPosition")
        sample.connect(pointerSpot, "output", to: pointer, "inputPosition")
        sample.connect(tipFirst, "outputOrientation", to: aim, "inputAimOffset")
        sample.connect(aim, "outputOrientation", to: pointer, "inputOrientation")

        sample.publishControl(pointerSpot, "input", as: "Pointer Position")
        sample.publishControl(tipFirst, "inputX", as: "Tip Angle (-90 at, 90 away)")
        sample.publishControl(clock, "inputNumber", as: "Ball Speed")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Look at a Moving Object

    The ball goes wherever it likes. The pointer always finds it, even when it swings round the back.

    ### The recipe

    **Look at the Ball** is an *Orientation Compose* set to **Target**. It needs two places:

    - **Position**: where the *looker* is.
    - **Target**: where the thing to look at is.

    Notice that **Pointer Spot** goes to **two** places: the pointer itself, and the aim. The aim has to know where it's looking *from*. Forget that second wire and it points the wrong way as soon as the pointer moves.

    ### Which side is the front?

    Aiming turns an object so its **-Z** side faces the target. That's the way cameras look, so a camera needs nothing more.

    A cone is built pointing **up**. Without help, its *side* would face the ball. **Tip First** turns it a quarter turn before it's aimed, and goes into **Aim Offset**.

    Handy offsets:

    - Cones, and anything that points **up**: *X* = **-90**
    - Text, pictures, and anything that faces **you** (+Z): *Y* = **180**
    - Cameras: nothing
    """

    static let tryThis = """
    ### Try this

    1. Change **Pointer Position**. It still finds the ball.
    2. Set **Tip Angle** to **90**. Now it's scared of the ball. Set it to **0** to see why the offset is needed.
    3. Unwire **Pointer Spot** from **Look at the Ball**, then move the pointer. That's the most common mistake!
    4. Swap **Pointer Shape** for **3D Text Geometry**. Which offset makes it readable from the ball?
    5. Replace **Ball Spot** with your **Cursor**, or a hand from *Hand Tracking*.
    """
}
