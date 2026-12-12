import Fabric
import simd

/// Two arrows, joined end to end, and the single arrow that gets you there directly.
@MainActor
enum AddingVectors: SampleLesson
{
    static let fileName = "04 - Adding Vectors.fabric"

    /// Everything a long box needs to become a line from one place to another.
    static let arrowFormula = """
    in from: vec3; in to: vec3;
    let along = to - from;
    out middle = (from + to) * 0.5;
    out size = vec3(max(length(along), 0.001), 1, 1);
    out angle = degrees(atan2(along.y, along.x))
    """

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let start = sample.add(PassThroughNode<simd_float3>(context: context), column: 1, row: 0, named: "Start")
        sample.set(start, "input", to: simd_float3(-1.1, -0.6, 0.0))
        let first = sample.add(PassThroughNode<simd_float3>(context: context), column: 1, row: 1, named: "First Step")
        sample.set(first, "input", to: simd_float3(1.4, 0.2, 0.0))
        let clock = sample.addClock(rate: 0.8, column: 0, row: 2, named: "Clock")
        let second = sample.addMathExpression("vec3(cos(time) * 0.6, 0.5 + sin(time) * 0.4, 0)", column: 1, row: 2, named: "Second Step")
        sample.connect(clock, "outputNumber", to: second, "time")

        let afterFirst = sample.addMathExpression("in a: vec3; in b: vec3; out sum = a + b", column: 2, row: 1, named: "Start + First")
        let afterBoth = sample.addMathExpression("in a: vec3; in b: vec3; out sum = a + b", column: 3, row: 2, named: "… + Second")
        sample.connect(start, "output", to: afterFirst, "a")
        sample.connect(first, "output", to: afterFirst, "b")
        sample.connect(afterFirst, "sum", to: afterBoth, "a")
        sample.connect(second, "result", to: afterBoth, "b")

        let stick = sample.addBox(width: 1.0, height: 0.025, depth: 0.01, column: 5, row: 3, named: "Stick Shape")
        let arrows: [(name: String, color: simd_float4, from: (Node, String), to: (Node, String))] = [
            ("First", SampleColors.blue, (start, "output"), (afterFirst, "sum")),
            ("Second", SampleColors.orange, (afterFirst, "sum"), (afterBoth, "sum")),
            ("Shortcut", SampleColors.white, (start, "output"), (afterBoth, "sum")),
        ]
        for (row, arrow) in arrows.enumerated()
        {
            let place = sample.addMathExpression(Self.arrowFormula, column: 4, row: row, named: "\(arrow.name) from A to B")
            let turn = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 5, row: row, named: "\(arrow.name) Turn")
            let look = sample.addColorMaterial(arrow.color, column: 5, row: row + 4, named: "\(arrow.name) Color")
            let mesh = sample.addMesh(stick, look, column: 6, row: row, named: arrow.name)
            sample.connect(arrow.from.0, arrow.from.1, to: place, "from")
            sample.connect(arrow.to.0, arrow.to.1, to: place, "to")
            sample.connect(place, "middle", to: mesh, "inputPosition")
            sample.connect(place, "size", to: mesh, "inputScale")
            sample.connect(place, "angle", to: turn, "inputZ")
            sample.connect(turn, "outputOrientation", to: mesh, "inputOrientation")

            // A dot at the pointy end
            let tip = sample.addDot(radius: 0.05, look: look, column: 7, row: row, named: "\(arrow.name) End")
            sample.connect(arrow.to.0, arrow.to.1, to: tip, "inputPosition")
        }

        sample.publishControl(start, "input", as: "Start")
        sample.publishControl(first, "input", as: "First Step")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Adding Vectors

    A **vector** is a few numbers that belong together. A *Vector 3* holds X, Y and Z.

    It can mean two things, and it helps to know which:

    - **A place**: "stand at (1, 2, 0)".
    - **A step**: "walk 1 right and 2 up".

    ### Place + step = new place

    1. Begin at **Start**.
    2. Walk the **First Step** (blue).
    3. From there, walk the **Second Step** (orange).

    The **white** line goes straight to the same spot. It *is* the two steps added together. Adding vectors just means adding each part: X with X, Y with Y, Z with Z.

    ### The other way round

    **There − here = the step to take.** Subtract where you are from where you want to be, and you get an arrow pointing the right way. That one sum is behind everything that chases, aims or follows.

    ### Math Expression knows vectors

    Write `in a: vec3` and the node grows an input that takes all three numbers on one wire. *Number Math* only does single numbers.
    """

    static let tryThis = """
    ### Try this

    1. Set **First Step** to **(0, 0, 0)**. Blue vanishes, and white lies exactly on orange.
    2. Move **Start**. The whole drawing moves and keeps its shape, because the steps haven't changed.
    3. In **… + Second**, change `a + b` to `a + b * 0.5`. You only walk half the second step.
    4. Open **First from A to B** to see how a plain box becomes a line: find the middle, the length and the angle.
    """
}
