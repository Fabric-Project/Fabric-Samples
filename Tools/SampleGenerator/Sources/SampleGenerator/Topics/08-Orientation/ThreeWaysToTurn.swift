import Fabric
import simd

/// The three ways to make an Orientation, side by side.
@MainActor
enum ThreeWaysToTurn: SampleLesson
{
    static let fileName = "01 - Three Ways to Turn.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let degrees = sample.add(NumberIntegralNode(context: context), column: 0, row: 0, named: "Degrees per Second")
        sample.set(degrees, "inputNumber", to: Float(45.0))

        let euler = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 1, row: 0, named: "1. Euler")
        let axisAngle = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.axisAngle), column: 1, row: 1, named: "2. Axis + Angle")
        sample.set(axisAngle, "inputAxis", to: simd_float3(1.0, 1.0, 0.0))

        let clock = sample.add(CurrentTimeNode(context: context), column: 0, row: 2, named: "Clock")
        let ballSpot = sample.addMathExpression("vec3(0.95 + cos(seconds) * 0.4, sin(seconds) * 0.4, 0.2)", column: 0, row: 3, named: "Ball Spot")
        let tipFirst = OrientationParts.addTipFirst(sample, column: 0, row: 4)
        let target = OrientationParts.addAim(sample, column: 1, row: 2, named: "3. Target")
        sample.set(target, "inputPosition", to: simd_float3(0.95, 0.0, 0.0))

        let shape = OrientationParts.addPointerShape(sample, column: 2, row: 0)
        let look = sample.addPhysicalMaterial(OrientationParts.pointerColor, roughness: 0.4, column: 2, row: 1, named: "Pointer Look")
        let left = sample.addMesh(shape, look, column: 3, row: 0, named: "Turned by Euler", at: simd_float3(-0.95, 0.0, 0.0))
        let middle = sample.addMesh(shape, look, column: 3, row: 1, named: "Turned by Axis + Angle")
        let right = sample.addMesh(shape, look, column: 3, row: 2, named: "Turned by Target", at: simd_float3(0.95, 0.0, 0.0))
        let ball = OrientationParts.addBall(sample, radius: 0.06, column: 3, row: 3)
        _ = OrientationParts.addLight(sample, column: 3, row: 4)

        sample.connect(degrees, "outputNumber", to: euler, "inputZ")
        sample.connect(degrees, "outputNumber", to: axisAngle, "inputAngle")
        sample.connect(clock, "outputNumber", to: ballSpot, "seconds")
        sample.connect(ballSpot, "result", to: target, "inputTarget")
        sample.connect(tipFirst, "outputOrientation", to: target, "inputAimOffset")
        sample.connect(euler, "outputOrientation", to: left, "inputOrientation")
        sample.connect(axisAngle, "outputOrientation", to: middle, "inputOrientation")
        sample.connect(target, "outputOrientation", to: right, "inputOrientation")
        sample.connect(ballSpot, "result", to: ball, "inputPosition")

        sample.publishControl(degrees, "inputNumber", as: "Degrees per Second")
        sample.publishControl(euler, "inputX", as: "Euler X (Pitch)")
        sample.publishControl(euler, "inputY", as: "Euler Y (Yaw)")
        sample.publishControl(axisAngle, "inputAxis", as: "Axis")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Three Ways to Turn

    Which way is it facing? That's its **orientation**. Objects, lights and cameras all have an *Orientation* input, and **Orientation Compose** is the node that fills it. Its Settings offer three ways to describe a turn.

    ### 1. Euler: three dials (left)

    *X*, *Y* and *Z*, each in degrees. Tip, turn, tilt. The easiest to understand, and great for a spin or a fixed angle.

    ### 2. Axis + Angle: one skewer (middle)

    Push a stick through the object in any direction, then twirl it. *Axis* is the stick and *Angle* is how far. Great for a smooth spin around a slanted line.

    ### 3. Target: look over there (right)

    No angles at all. Say where you **are** and where to **look**, and the node works out the rest. This is the one you want for anything that watches, follows, aims or chases. The rest of this topic is about it.

    ### Why does the output have four numbers?

    All three give the same thing: a **quaternion**, four numbers that hold a turn. You never need to read or type them. Just wire them on.
    """

    static let tryThis = """
    ### Try this

    1. Set **Axis** to `0, 1, 0`, then `0, 0, 1`.
    2. Change **Euler X** and **Euler Y** while it spins. Set X to **90**: two of the dials now seem to do the same thing. That muddle is called *gimbal lock*, and the other two ways don't have it.
    3. Double-click an **Orientation Compose** and switch its type.
    4. Wire **3. Target** into all three pointers. Only the right one points exactly at the ball. Why? (Look at its *Position*.)
    """
}
