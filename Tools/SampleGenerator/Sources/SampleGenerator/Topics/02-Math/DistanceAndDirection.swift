import Fabric
import simd

/// A ring of dots that swell and lean away as something passes close by.
@MainActor
enum DistanceAndDirection: SampleLesson
{
    static let fileName = "05 - Distance and Direction.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let clock = sample.addClock(rate: 0.7, column: 0, row: 0, named: "Clock")
        let visitor = sample.addMathExpression("vec3(sin(time) * 1.3, sin(time * 1.6) * 0.6, 0)", column: 1, row: 0, named: "Visitor's Path")
        sample.connect(clock, "outputNumber", to: visitor, "time")
        let reach = sample.add(PassThroughNode<Float>(context: context), column: 1, row: 1, named: "Reach")
        sample.set(reach, "input", to: Float(0.9))
        let push = sample.add(PassThroughNode<Float>(context: context), column: 1, row: 2, named: "Push")
        sample.set(push, "input", to: Float(0.22))

        // One small formula, asked once for each of 91 dots
        let field = sample.addMathExpression("""
        in visitor: vec3; in reach: float; in push: float;
        let homes = [ vec3((mod(i, 13) - 6) * 0.25, (floor(i / 13) - 3) * 0.25, 0) for i in 0..<91 ];
        out places = [ translate(home + (home - visitor) / max(distance(home, visitor), 0.001) * push * saturate(1 - distance(home, visitor) / reach)) * scale(0.4 + 1.2 * saturate(1 - distance(home, visitor) / reach)) for home in homes ]
        """, column: 2, row: 0, named: "How Far, and Which Way")
        let stream = sample.add(ArrayToStreamNode(context: context, strategy: PortType.Transform), column: 3, row: 0, named: "To the Graphics Card")
        let dotShape = sample.add(CircleGeometryNode(context: context), column: 3, row: 1, named: "Dot Shape")
        sample.set(dotShape, "inputSize", to: Float(0.045))
        let dotLook = sample.addColorMaterial(SampleColors.blue, column: 3, row: 2, named: "Dot Color")
        let dots = sample.add(InstancedMeshNode(context: context), column: 4, row: 0, named: "Dots")

        let visitorLook = sample.addColorMaterial(SampleColors.orange, column: 3, row: 3, named: "Visitor Color")
        let visitorDot = sample.addDot(radius: 0.06, look: visitorLook, column: 4, row: 3, named: "Visitor")

        sample.connect(visitor, "result", to: field, "visitor")
        sample.connect(reach, "output", to: field, "reach")
        sample.connect(push, "output", to: field, "push")
        sample.connect(field, "places", to: stream, "inputArray")
        sample.connect(stream, "outputStream", to: dots, "inputTransforms")
        sample.connect(dotShape, "outputGeometry", to: dots, "inputGeometry")
        sample.connect(dotLook, "outputMaterial", to: dots, "inputMaterial")
        sample.connect(visitor, "result", to: visitorDot, "inputPosition")

        sample.publishControl(reach, "input", as: "Reach")
        sample.publishControl(push, "input", as: "Push")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Distance and Direction

    An orange visitor wanders through a crowd. Each blue dot asks two questions:

    1. **How far away is it?** That's *distance*, one number.
    2. **Which way is away from it?** That's *direction*, an arrow.

    ### From far to strong

    "Near" should mean *more*, but a distance gets *smaller* as you get close. So we flip it:

    `1 − distance ÷ reach`

    At the visitor that's **1**. At the edge of its **reach** it's **0**. Beyond that it would go below 0, so `saturate` stops it there. (*Saturate* is a Clamp from 0 to 1.)

    That one number makes each dot bigger, and pushes it further.

    ### From arrow to direction

    `home − visitor` is an arrow pointing away, but it's long for far dots and short for near ones. **Divide it by its own length** and every arrow is exactly 1 long. Only the direction is left. That's called **normalizing**.

    `max(…, 0.001)` is there in case a dot is exactly on the visitor, so we never divide by zero.
    """

    static let tryThis = """
    ### Try this

    1. Set **Push** to **-0.3**. The dots lean *in*.
    2. Set **Reach** to **3**. Everyone notices.
    3. Wire a **Cursor**'s position in as the visitor. Cursor gives a *Vector 2*, so take it apart and compose a *Vector 3*.
    4. Ninety-one dots is easy for a Math Expression. For thousands, use the *Streams* nodes: the same sums, on the graphics card.
    """
}
