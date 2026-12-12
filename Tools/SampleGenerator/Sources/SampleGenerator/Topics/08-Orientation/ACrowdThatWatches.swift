import Fabric
import simd

/// Forty-five pointers, one aim each, all from a single set of nodes in an Iterator.
@MainActor
enum ACrowdThatWatches: SampleLesson
{
    static let fileName = "05 - A Crowd That Watches.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let clock = sample.add(NumberIntegralNode(context: context), column: 0, row: 0, named: "Ball Speed")
        sample.set(clock, "inputNumber", to: Float(0.7))
        let ballSpot = sample.addMathExpression("vec3(cos(time) * 1.1, sin(time * 1.7) * 0.6, 0.45)", column: 1, row: 0, named: "Ball Spot")

        let crowd = sample.add(IteratorNode(context: context), column: 3, row: 0, named: "Crowd")
        sample.set(crowd, "inputIteratonCount", to: 45)
        let targetInlet = addWatcher(sample, inside: crowd)
        let ball = OrientationParts.addBall(sample, column: 3, row: 1)
        _ = OrientationParts.addLight(sample, column: 3, row: 2)

        sample.connect(clock, "outputNumber", to: ballSpot, "time")
        sample.connect(sample.port(ballSpot, "result"), to: targetInlet)
        sample.connect(ballSpot, "result", to: ball, "inputPosition")

        sample.publishControl(clock, "inputNumber", as: "Ball Speed")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)
        sample.note(insideNote, .left, inside: crowd)

        return sample
    }

    /// One watcher, placed by its turn. Returns the inlet for what to watch.
    private static func addWatcher(_ sample: SampleBuilder, inside crowd: IteratorNode) -> Fabric.Port
    {
        let context = sample.context

        let info = sample.add(IteratorInfoNode(context: context), column: 0, row: 0, named: "Which One Am I?", inside: crowd)
        let place = sample.addMathExpression("vec3((mod(index, 9) - 4) * 0.3, (floor(index / 9) - 2) * 0.36, 0)", column: 1, row: 0, named: "My Spot", inside: crowd)
        let target = sample.add(PassThroughNode<simd_float3>(context: context), column: 1, row: 1, named: "What to Watch", inside: crowd)
        let tipFirst = OrientationParts.addTipFirst(sample, column: 1, row: 2, inside: crowd)
        let aim = OrientationParts.addAim(sample, column: 2, row: 0, named: "Look at It", inside: crowd)
        let shape = OrientationParts.addPointerShape(sample, radius: 0.06, height: 0.26, column: 2, row: 1, inside: crowd)
        let look = sample.addPhysicalMaterial(OrientationParts.pointerColor, roughness: 0.4, column: 2, row: 2, named: "Pointer Look", inside: crowd)
        let pointer = sample.addMesh(shape, look, column: 3, row: 0, named: "Pointer", inside: crowd)

        sample.connect(info.outputIndex, to: sample.port(place, "index"))
        sample.connect(place, "result", to: aim, "inputPosition")
        sample.connect(place, "result", to: pointer, "inputPosition")
        sample.connect(target, "output", to: aim, "inputTarget")
        sample.connect(tipFirst, "outputOrientation", to: aim, "inputAimOffset")
        sample.connect(aim, "outputOrientation", to: pointer, "inputOrientation")

        return sample.publish(target, "input", as: "What to Watch", from: crowd)
    }

    static let introduction = """
    # A Crowd That Watches

    Forty-five pointers, and every one is turned a *different* amount, because every one is looking from a different place.

    You don't need forty-five aims. **Crowd** is an **Iterator**: it holds **one** pointer and draws it again and again, in a new spot each time.

    **Ball Spot** goes in through the published **What to Watch** port. It's the same for everyone.

    Double-click **Crowd** to see inside. It's *Look at a Moving Object*, with one node added to choose the spot.
    """

    static let tryThis = """
    ### Try this

    1. Wire the **Cursor** in place of **Ball Spot**, the way *Eyes Follow the Mouse* does.
    2. Inside **Crowd**, set **Tip First**'s *X* to **90**. Now they all hide from it.
    3. Change the `0.45` in **Ball Spot** to **0**. The ball rolls right through the crowd.
    4. Inside, wire the aim into a **Box Geometry** that's long and flat: a wall of shutters.
    """

    static let insideNote = """
    ### Inside: one watcher

    1. **Which One Am I?** counts 0, 1, 2 … 44.
    2. **My Spot** turns that into a place in a grid 9 wide. `mod(index, 9)` is the column, and `floor(index / 9)` is the row.
    3. **Look at It** aims from *my* spot to the thing to watch.
    """
}
