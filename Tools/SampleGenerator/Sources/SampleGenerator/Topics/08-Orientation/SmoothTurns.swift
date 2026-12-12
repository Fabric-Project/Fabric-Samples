import Fabric
import simd

/// The same jumpy target, followed two ways: snapping, and easing.
@MainActor
enum SmoothTurns: SampleLesson
{
    static let fileName = "06 - Smooth Turns.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        // A new random place every two seconds
        let pulse = sample.add(NumberPulseNode(context: context), column: 0, row: 0, named: "Time to Move")
        sample.set(pulse, "inputPeriod", to: Float(2.0))
        let randomAcross = sample.add(NumberGeneratorNode(context: context), column: 1, row: 0, named: "Random Across")
        let randomUp = sample.add(NumberGeneratorNode(context: context), column: 1, row: 1, named: "Random Up")
        let ballSpot = sample.addMathExpression("vec3(across * 2 - 1, up * 1.4 - 0.7, 0.5)", column: 2, row: 0, named: "Ball Spot")

        let ease = sample.add(TweenNode(context: context, portType: .Vector3), column: 3, row: 1, named: "Take Your Time")
        sample.set(ease, "inputDuration", to: Float(0.9))
        sample.set(ease, "inputEasing", to: "Out Back")

        let tipFirst = OrientationParts.addTipFirst(sample, column: 3, row: 2)
        let shape = OrientationParts.addPointerShape(sample, radius: 0.13, height: 0.55, column: 4, row: 2)
        let snappyLook = sample.addPhysicalMaterial(simd_float4(0.6, 0.6, 0.65, 1.0), roughness: 0.4, column: 4, row: 3, named: "Gray")
        let smoothLook = sample.addPhysicalMaterial(OrientationParts.pointerColor, roughness: 0.4, column: 4, row: 4, named: "Blue")

        let snappyPlace = simd_float3(-0.6, 0.0, 0.0)
        let smoothPlace = simd_float3(0.6, 0.0, 0.0)
        let snappyAim = OrientationParts.addAim(sample, column: 4, row: 0, named: "Look Right Now")
        sample.set(snappyAim, "inputPosition", to: snappyPlace)
        let smoothAim = OrientationParts.addAim(sample, column: 4, row: 1, named: "Look Smoothly")
        sample.set(smoothAim, "inputPosition", to: smoothPlace)
        let snappy = sample.addMesh(shape, snappyLook, column: 5, row: 0, named: "Snaps", at: snappyPlace)
        let smooth = sample.addMesh(shape, smoothLook, column: 5, row: 1, named: "Eases", at: smoothPlace)
        let ball = OrientationParts.addBall(sample, radius: 0.06, column: 5, row: 5)
        _ = OrientationParts.addLight(sample, column: 5, row: 2)

        sample.connect(pulse, "outputSignal", to: randomAcross, "inputSignal")
        sample.connect(pulse, "outputSignal", to: randomUp, "inputSignal")
        sample.connect(randomAcross, "outputValue", to: ballSpot, "across")
        sample.connect(randomUp, "outputValue", to: ballSpot, "up")
        sample.connect(ballSpot, "result", to: ball, "inputPosition")
        sample.connect(ballSpot, "result", to: snappyAim, "inputTarget")
        sample.connect(ballSpot, "result", to: ease, "inputTarget")
        sample.connect(ease, "outputValue", to: smoothAim, "inputTarget")
        for aim in [snappyAim, smoothAim]
        {
            sample.connect(tipFirst, "outputOrientation", to: aim, "inputAimOffset")
        }
        sample.connect(snappyAim, "outputOrientation", to: snappy, "inputOrientation")
        sample.connect(smoothAim, "outputOrientation", to: smooth, "inputOrientation")

        sample.publishControl(ease, "inputDuration", as: "Turn Time (secs)")
        sample.publishControl(ease, "inputEasing", as: "Easing")
        sample.publishControl(pulse, "inputPeriod", as: "Seconds Between Jumps")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Smooth Turns

    The ball jumps somewhere new every two seconds. Both pointers look at it. Only one looks **alive**.

    ### Smooth the target, not the turn

    The **gray** one aims straight at the ball, so it snaps round in a single frame.

    The **blue** one aims at an *imaginary* ball. **Take Your Time** (*Tween*) slides that imaginary ball from the old spot to the new one. The pointer simply keeps looking at it, and the turn comes out smooth.

    Why not smooth the angles? Because angles go round in circles. Going from 350° to 10° is a small step, but a smoother sees a drop of 340 and spins the long way round. A *place* never has that problem.

    ### A little too far

    The easing is **Out Back**: it swings slightly past and settles. Heads, hands and cameras all do this.
    """

    static let tryThis = """
    ### Try this

    1. Change **Easing** to **Linear**, **Cubic**, then **Out Elastic**.
    2. Set **Turn Time** longer than **Seconds Between Jumps**. It never quite catches up.
    3. Following something that moves *all the time*, like a mouse? Swap the Tween for a **Number Smooth** on each of X, Y and Z.
    4. Already have two *orientations*? **Value Blend** set to **Quaternion** takes the short way round from one to the other.
    """
}
