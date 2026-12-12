import Fabric
import simd

/// One cube drawn many times, each a little different. From the older
/// "Iterator Test" (and its identical "Iterator Test copy").
@MainActor
enum IteratorBasics: SampleLesson
{
    static let fileName = "01 - Iterator Basics.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let spinSpeed = sample.add(PassThroughNode<Float>(context: context), column: 0, row: 0, named: "Spin Speed")
        sample.set(spinSpeed, "input", to: Float(40.0))

        let iterator = sample.add(IteratorNode(context: context), column: 1, row: 0, named: "Repeat the Cube")
        sample.set(iterator, "inputIteratonCount", to: 7)
        let speedInlet = addCube(sample, inside: iterator)

        let light = sample.add(DirectionalLightNode(context: context), column: 1, row: 1, named: "Light")
        sample.set(light, "inputPosition", to: simd_float3(1.0, 2.0, 5.0))
        sample.set(light, "inputIntensity", to: Float(2.5))

        sample.connect(sample.port(spinSpeed, "output"), to: speedInlet)
        sample.publishControl(iterator, "inputIteratonCount", as: "How Many")
        sample.publishControl(spinSpeed, "input", as: "Spin Speed")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)
        sample.note(insideNote, .left, inside: iterator)

        return sample
    }

    /// Everything about one cube that depends on its turn. Returns the Spin Speed inlet.
    private static func addCube(_ sample: SampleBuilder, inside iterator: IteratorNode) -> Fabric.Port
    {
        let context = sample.context

        let info = sample.add(IteratorInfoNode(context: context), column: 0, row: 0, named: "Which Turn Is It?", inside: iterator)
        let time = sample.add(CurrentTimeNode(context: context), column: 0, row: 1, named: "Seconds", inside: iterator)

        let place = sample.addMathExpression("vec3(progress * 2.4 - 1.2, 0, 0)", column: 1, row: 0, named: "Place in the Row", inside: iterator)
        let angle = sample.addMathExpression("seconds * speed + index * 20", column: 1, row: 1, named: "Angle", inside: iterator)
        let size = sample.addMathExpression("vec3(1, 1, 1) * (0.2 + 0.12 * sin(seconds * 2 + index))", column: 1, row: 2, named: "Size", inside: iterator)
        let color = sample.addMathExpression("vec4(1 - progress, 0.35, 0.2 + progress * 0.8, 1)", column: 1, row: 3, named: "Color", inside: iterator)

        let turn = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 2, row: 1, named: "Turn", inside: iterator)
        let cubeShape = sample.addBox(width: 1.0, height: 1.0, depth: 1.0, column: 2, row: 2, named: "Cube Shape", inside: iterator)
        let cubeLook = sample.addPhysicalMaterial(simd_float4(1.0, 1.0, 1.0, 1.0), roughness: 0.5, column: 2, row: 3, named: "Cube Look", inside: iterator)
        let cube = sample.addMesh(cubeShape, cubeLook, column: 3, row: 0, named: "Cube", inside: iterator)

        sample.connect(info.outputProgress, to: sample.port(place, "progress"))
        sample.connect(info.outputProgress, to: sample.port(color, "progress"))
        sample.connect(info.outputIndex, to: sample.port(angle, "index"))
        sample.connect(info.outputIndex, to: sample.port(size, "index"))
        sample.connect(time, "outputNumber", to: angle, "seconds")
        sample.connect(time, "outputNumber", to: size, "seconds")

        sample.connect(place, "result", to: cube, "inputPosition")
        sample.connect(angle, "result", to: turn, "inputX")
        sample.connect(angle, "result", to: turn, "inputY")
        sample.connect(turn, "outputOrientation", to: cube, "inputOrientation")
        sample.connect(size, "result", to: cube, "inputScale")
        sample.connect(color, "result", to: cubeLook, "inputBaseColor")

        return sample.publish(angle, "speed", as: "Spin Speed", from: iterator)
    }

    static let introduction = """
    # Iterator Basics

    There's only **one cube** in this document. The **Iterator** draws it seven times.

    An **Iterator** is a Sub Graph that runs its insides again and again in a single frame. If every turn were the same you'd get seven cubes in one spot. The trick is to make each turn a little **different**.

    Double-click **Repeat the Cube** to see how.

    ### Iterator or Instanced Mesh?

    - **Iterator** runs every node inside, every turn. *Anything* can change: position, color, shape, text, even which nodes matter. Great for tens of things, up to a hundred or so.
    - **Instanced Mesh** draws one shape at thousands of places in one go, all with the same material. Great for crowds. See *Streams* and the Getting Started lessons.

    Start with an Iterator. Switch when you want thousands.
    """

    static let tryThis = """
    ### Try this

    1. Change **How Many** from **1** to **40**.
    2. Change **Spin Speed**.
    3. Step inside and change **Place in the Row** to a ring: `vec3(cos(progress * 6.28), sin(progress * 6.28), 0) * 0.8`
    4. Now a spiral: `vec3(cos(progress * 12), sin(progress * 12), 0) * progress`
    5. Swap **Cube Shape** for **2D Text Geometry**, and wire **Which Turn Is It?**'s *Current Iteration* into *Text*. Numbered cubes!
    """

    static let insideNote = """
    ### Inside the Iterator

    Everything here runs once for each cube.

    **Which Turn Is It?** (*Iterator Info*) is the node that makes it work:

    - **Current Iteration** counts 0, 1, 2, 3…
    - **Iterator Progress** goes from 0 on the first turn to 1 on the last, however many there are.
    - **Number of Iterations** is the total.

    Four *Math Expressions* turn those into what's special about this cube: where it is, how far it's turned, how big, and what color.

    Any free name in an expression becomes an input port, like `progress` or `seconds`.

    > Use **Seconds**, not a *Number Integral*, for time in here. An Integral adds up once every *turn*, so seven cubes would make it run seven times too fast.
    """
}
