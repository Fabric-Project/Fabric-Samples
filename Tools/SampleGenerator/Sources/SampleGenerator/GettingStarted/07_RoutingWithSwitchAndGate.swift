import Fabric
import simd

/// Lesson 07: routing. A Switch picks one of many inputs to pass on; a Gate
/// sends one input to one of many outputs. Matrix Switch, which does many to
/// many, is described but not wired: its routes come from a Dictionary.
@MainActor
enum RoutingWithSwitchAndGate: SampleLesson
{
    static let fileName = "07 - Routing with Switch and Gate.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        // Switch: three shapes in, one comes out
        let sphereGeometry = sample.add(SphereGeometryNode(context: context), column: 2, row: 0)
        sample.set(sphereGeometry, "inputRadius", to: Float(0.3))

        let boxGeometry = sample.add(BoxGeometryNode(context: context), column: 2, row: 1)
        sample.set(boxGeometry, "inputWidthParam", to: Float(0.5))
        sample.set(boxGeometry, "inputHeightParam", to: Float(0.5))
        sample.set(boxGeometry, "inputDepthParam", to: Float(0.5))

        let torusGeometry = sample.add(TorusGeometryNode(context: context), column: 2, row: 2)
        sample.set(torusGeometry, "inputMinorRadius", to: Float(0.1))
        sample.set(torusGeometry, "inputMajorRadius", to: Float(0.3))

        let pickShape = sample.add(SwitchNode(context: context, routeCount: 3, portType: .Geometry), column: 3, row: 0, named: "Pick a Shape")

        let shapeLook = sample.add(BasicDiffuseMaterialNode(context: context), column: 5, row: 1, named: "Shape Look")
        sample.set(shapeLook, "inputColor", to: simd_float4(0.55, 0.45, 1.0, 1.0))

        let shapeShifter = sample.add(MeshNode(context: context), column: 6, row: 0, named: "Shape Shifter")
        sample.set(shapeShifter, "inputPosition", to: simd_float3(0.0, 0.45, 0.0))

        let light = sample.add(DirectionalLightNode(context: context), column: 6, row: 2, named: "Light")
        sample.set(light, "inputPosition", to: simd_float3(1.0, 2.0, 4.0))

        sample.connect(sphereGeometry, "outputGeometry", to: pickShape, "input0")
        sample.connect(boxGeometry, "outputGeometry", to: pickShape, "input1")
        sample.connect(torusGeometry, "outputGeometry", to: pickShape, "input2")
        sample.connect(pickShape, "output", to: shapeShifter, "inputGeometry")
        sample.connect(shapeLook, "outputMaterial", to: shapeShifter, "inputMaterial")

        // The timer: seconds × a rate, counted round and round
        let time = sample.add(CurrentTimeNode(context: context), column: 0, row: 3)

        let shapeRate = addMathNode(sample, named: "× Shape Rate", operation: "Multiply", by: 0.5, column: 1, row: 3)
        let countToThree = addMathNode(sample, named: "Count 0, 1, 2", operation: "Modulo", by: 3.0, column: 2, row: 3)

        let swapRate = addMathNode(sample, named: "× Swap Rate", operation: "Multiply", by: 1.0, column: 1, row: 4)
        let countToTwo = addMathNode(sample, named: "Count 0, 1", operation: "Modulo", by: 2.0, column: 2, row: 4)

        sample.connect(time, "outputNumber", to: shapeRate, "inputNumber1")
        sample.connect(shapeRate, "outputNumber", to: countToThree, "inputNumber1")
        sample.connect(countToThree, "outputNumber", to: pickShape, "inputIndex")
        sample.connect(time, "outputNumber", to: swapRate, "inputNumber1")
        sample.connect(swapRate, "outputNumber", to: countToTwo, "inputNumber1")

        // Gate: one position in, it goes to one of two balls
        let cursor = sample.add(CursorNode(context: context), column: 2, row: 5, named: "Mouse")
        let mouseApart = sample.add(DecomposeVectorNode(context: context, strategy: VectorType.float2), column: 3, row: 5, named: "Mouse X and Y")
        let mouseSpot = sample.add(ComposeVectorNode(context: context, strategy: VectorType.float3), column: 4, row: 5, named: "Mouse Spot")

        let whoFollows = sample.add(GateNode(context: context, routeCount: 2, portType: .Vector3), column: 5, row: 5, named: "Who Follows")

        let ballGeometry = sample.add(SphereGeometryNode(context: context), column: 4, row: 6)
        sample.set(ballGeometry, "inputRadius", to: Float(0.12))

        let orangeLook = sample.add(BasicColorMaterialNode(context: context), column: 5, row: 6, named: "Orange Look")
        sample.set(orangeLook, "inputColor", to: simd_float4(1.0, 0.55, 0.2, 1.0))

        let greenLook = sample.add(BasicColorMaterialNode(context: context), column: 5, row: 7, named: "Green Look")
        sample.set(greenLook, "inputColor", to: simd_float4(0.35, 0.9, 0.5, 1.0))

        let orangeBall = sample.add(MeshNode(context: context), column: 6, row: 5, named: "Orange Ball")
        let greenBall = sample.add(MeshNode(context: context), column: 6, row: 6, named: "Green Ball")

        sample.connect(countToTwo, "outputNumber", to: whoFollows, "inputIndex")
        sample.connect(cursor.outputCursorPositionInFabricUnits, to: sample.port(mouseApart, "inputVector"))
        sample.connect(mouseApart, "outputComponent0", to: mouseSpot, "inputComponent0")
        sample.connect(mouseApart, "outputComponent1", to: mouseSpot, "inputComponent1")
        sample.connect(mouseSpot, "outputVector", to: whoFollows, "input")
        sample.connect(whoFollows, "output0", to: orangeBall, "inputPosition")
        sample.connect(whoFollows, "output1", to: greenBall, "inputPosition")
        sample.connect(ballGeometry, "outputGeometry", to: orangeBall, "inputGeometry")
        sample.connect(ballGeometry, "outputGeometry", to: greenBall, "inputGeometry")
        sample.connect(orangeLook, "outputMaterial", to: orangeBall, "inputMaterial")
        sample.connect(greenLook, "outputMaterial", to: greenBall, "inputMaterial")

        sample.publishControl(shapeRate, "inputNumber2", as: "Shape Changes per Second")
        sample.publishControl(swapRate, "inputNumber2", as: "Swaps per Second")

        sample.note(introduction, .left)
        sample.note(switchNote, .right)
        sample.note(gateNote, .right)
        sample.note(timerNote, .right)
        sample.note(tryThis, .below)
        sample.note(matrixNote, .below)

        return sample
    }

    static func addMathNode(_ sample: SampleBuilder, named friendlyName: String, operation: String, by operand: Float, column: Int, row: Int) -> NumberBinaryOperator
    {
        let math = sample.add(NumberBinaryOperator(context: sample.context), column: column, row: row, named: friendlyName)
        sample.set(math, "inputParam", to: operation)
        sample.set(math, "inputNumber2", to: operand)
        return math
    }

    static let introduction = """
    # 07 · Routing: Choosing Where Things Go

    So far every wire was fixed: what goes in one end always comes out the other.

    **Routing** nodes let you change the path *while it runs*, like a railway switch or a TV remote. They don't change what flows through them. They only decide **which way it goes**.

    ### Count from 0

    Every routing node has an **Index**: a whole number that says which path is open. Fabric counts from **0**, so with three paths the choices are **0, 1 and 2**.

    ### Two directions

    - A **Switch** has many inputs and **one output**. The Index picks which input gets through. *Top half of this graph.*
    - A **Gate** has **one input** and many outputs. The Index picks which output it goes to. *Bottom half.*

    Here a little timer works both Indexes for you, so you can watch routing happen. In your own graphs it might be a button, a beat, a hand gesture or a keypress.

    ### Any kind of thing

    Routing nodes carry anything: numbers, colors, positions, even whole shapes. Select one and switch on **Settings** in the Inspector to set what *Type* it carries and how many *Routes* it has.

    ### Only the open path runs

    Remember lesson 01: Fabric only does work somebody asked for. A Switch only asks its *chosen* input for a value, so the other shapes aren't even built while they're not picked. Big graphs stay fast this way.
    """

    static let switchNote = """
    ### Switch: pick one of many

    **Pick a Shape** has three inputs: a sphere (0), a box (1) and a ring (2). Its single output feeds **Shape Shifter**.

    Every two seconds the timer moves its Index on, 0, 1, 2, 0, … and the same Mesh draws a different shape.

    Good for: changing scenes, swapping looks, choosing between effects, picking one of several cameras.
    """

    static let gateNote = """
    ### Gate: send one to one of many

    **Who Follows** takes one value, the mouse position, and sends it out of *one* of its outputs: 0 goes to the orange ball, 1 to the green one. The timer flips between them every second.

    Move the mouse over the output window. The ball that isn't chosen gets nothing new, so it **freezes** right where it was: the two balls take turns following you, leaving each other behind.

    Good for: taking turns, handing control from one object to another, turning parts of a graph on and off.
    """

    static let timerNote = """
    ### The timer

    **Graph Time** counts seconds. **× Shape Rate** speeds that count up or slows it down, and **Count 0, 1, 2** uses **Modulo** to wrap it: 0, 1, 2, then back to 0.

    The Index wants a whole number, so 1.7 becomes 1: Fabric rounds down, lesson 02's automatic conversion.

    **× Swap Rate** and **Count 0, 1** do the same for the Gate, with two routes instead of three.
    """

    static let tryThis = """
    ### Try this

    1. In the Inspector's **Published** section, set **Shape Changes per Second** to **3**. Then **0.2**.
    2. Set **Swaps per Second** to **4** and wave the mouse around: a trail of two balls. Set it to **0.25** to park one for a while.
    3. Take over by hand: delete the wire into **Pick a Shape**'s *Index* and type 0, 1 or 2 yourself.
    4. Select **Pick a Shape**, open its **Settings**, and set *Routes* to **4**. A new *Input 3* appears: wire in a Cone, and change **Count 0, 1, 2**'s *Number B* to 4.
    """

    static let matrixNote = """
    ### The big sibling: Matrix Switch

    A **Matrix Switch** has several inputs *and* several outputs, and can connect any input to any output at the same time, like a mixing desk.

    Its routes come from a **Dictionary**, a list of labelled values, such as "send input 0 to output 2". That's a bigger topic, so this lesson leaves it out. Once Switch and Gate feel easy, look it up in the node browser and try it.
    """
}
