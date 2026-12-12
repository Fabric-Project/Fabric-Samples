import Fabric
import simd

/// Lesson 02: port types, the conversions Fabric makes on its own, and
/// Compose / Decompose for everything else.
@MainActor
enum ColorCodedTypesAndCasting: SampleLesson
{
    static let fileName = "02 - Color Coded Types and Casting.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        // One number, many destinations
        let myNumber = sample.add(PassThroughNode<Float>(context: context), column: 0, row: 0, named: "My Number")
        sample.set(myNumber, "input", to: Float(0.5))

        let sphereGeometry = sample.add(SphereGeometryNode(context: context), column: 1, row: 0)
        // My Number fills one channel of each color; the other channels are fixed.
        let sphereColor = sample.add(MakeColorNode(context: context), column: 2, row: 0, named: "Make Sphere Color")
        sample.set(sphereColor, "inputG", to: Float(0.45))
        sample.set(sphereColor, "inputB", to: Float(1.0))
        let sphereLook = sample.add(BasicColorMaterialNode(context: context), column: 3, row: 0, named: "Sphere Look")
        let sphere = sample.add(MeshNode(context: context), column: 4, row: 0, named: "Sphere")

        let boxGeometry = sample.add(BoxGeometryNode(context: context), column: 0, row: 1)
        let scaleCompose = sample.add(ComposeVectorNode(context: context, strategy: VectorType.float3), column: 1, row: 1, named: "Make Scale")
        let boxColor = sample.add(MakeColorNode(context: context), column: 2, row: 1, named: "Make Box Color")
        sample.set(boxColor, "inputR", to: Float(1.0))
        sample.set(boxColor, "inputB", to: Float(0.2))
        let boxLook = sample.add(BasicColorMaterialNode(context: context), column: 3, row: 1, named: "Box Look")
        let box = sample.add(MeshNode(context: context), column: 4, row: 1, named: "Box")

        // Same color, same type: fits as is.
        sample.connect(myNumber, "output", to: sphereGeometry, "inputRadius")
        // Number to on/off: Fabric converts this one by itself.
        sample.connect(myNumber, "output", to: sphere, "inputVisible")
        // Number to three numbers: Vector Compose spreads it out.
        sample.connect(myNumber, "output", to: scaleCompose, "inputComponent0")
        sample.connect(myNumber, "output", to: scaleCompose, "inputComponent1")
        sample.connect(myNumber, "output", to: scaleCompose, "inputComponent2")
        sample.connect(scaleCompose, "outputVector", to: box, "inputScale")
        // Number to a color: Color From RGBA builds it, alpha stays at 1.
        sample.connect(myNumber, "output", to: sphereColor, "inputR")
        sample.connect(sphereColor, "outputColor", to: sphereLook, "inputColor")
        sample.connect(myNumber, "output", to: boxColor, "inputG")
        sample.connect(boxColor, "outputColor", to: boxLook, "inputColor")

        sample.connect(sphereGeometry, "outputGeometry", to: sphere, "inputGeometry")
        sample.connect(sphereLook, "outputMaterial", to: sphere, "inputMaterial")
        sample.connect(boxGeometry, "outputGeometry", to: box, "inputGeometry")
        sample.connect(boxLook, "outputMaterial", to: box, "inputMaterial")

        // Take apart, change, put back together: the box mirrors the sphere.
        let sphereSpot = sample.add(PassThroughNode<simd_float3>(context: context), column: 0, row: 2, named: "Position")
        sample.set(sphereSpot, "input", to: simd_float3(-0.7, 0.0, 0.0))

        let spotApart = sample.add(DecomposeVectorNode(context: context, strategy: VectorType.float3), column: 1, row: 2, named: "Take Spot Apart")

        let flipX = sample.add(NumberBinaryOperator(context: context), column: 2, row: 2, named: "Flip X")
        sample.set(flipX, "inputParam", to: "Multiply")
        sample.set(flipX, "inputNumber2", to: Float(-1.0))

        let mirroredSpot = sample.add(ComposeVectorNode(context: context, strategy: VectorType.float3), column: 3, row: 2, named: "Mirrored Spot")

        sample.connect(sphereSpot, "output", to: sphere, "inputPosition")
        sample.connect(sphereSpot, "output", to: spotApart, "inputVector")
        sample.connect(spotApart, "outputComponent0", to: flipX, "inputNumber1")
        sample.connect(flipX, "outputNumber", to: mirroredSpot, "inputComponent0")
        sample.connect(spotApart, "outputComponent1", to: mirroredSpot, "inputComponent1")
        sample.connect(spotApart, "outputComponent2", to: mirroredSpot, "inputComponent2")
        sample.connect(mirroredSpot, "outputVector", to: box, "inputPosition")

        sample.publishControl(myNumber, "input", as: "My Number")
        sample.publishControl(sphereSpot, "input", as: "Position")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)
        sample.note(composeAndDecompose, .below)

        return sample
    }

    static let introduction = """
    # 02 · Port Colors and Types

    Every input and output carries one *kind* of thing. Fabric calls these kinds **types**, and the color of a port's dot tells you its type.

    ### Colorful ports carry objects

    Geometry, Materials, Images and so on each have their own color. Only matching colors connect: a Material won't plug into a Geometry input.

    ### Grey ports carry values

    - **Number** (Float): one number, like 0.5.
    - **Int**: a whole number, like 3.
    - **Bool**: on or off.
    - **String**: text.
    - **Vectors**: groups of numbers. A *Vector 3* holds X, Y and Z, like a position. A *Color* holds Red, Green, Blue and Alpha (see-through-ness).

    For now all of these are grey, which makes them harder to tell apart. Hover over a port to see its exact type.

    ### Some values change shape by themselves

    **My Number** is a single number. Follow its wires:

    - **Radius** wants a number. It just fits.
    - **Visible** wants on/off. Fabric converts it for you: above 0 is *on*, 0 or less is *off*.

    Numbers, whole numbers, on/off and text all convert into each other automatically.

    ### Others need a Compose node

    One number won't plug straight into a **Scale** (3 numbers) or a **Color** (4 numbers). Fabric won't guess how to spread it out, so you tell it:

    - **Vector Compose** builds X, Y and Z from separate numbers. Here the same number goes into all three, so the box grows evenly.
    - **Color From RGBA** builds a color from Red, Green, Blue and Alpha. Here My Number fills just *one* of them and the rest are fixed: it's the Red in the sphere's color (blue to pink) and the Green in the box's (red to yellow).
    """

    static let composeAndDecompose = """
    ### Decompose takes things apart

    Along the bottom row, **Take Spot Apart** (a *Vector Decompose*) splits the **Position** into X, Y and Z. The sphere uses it as it is.

    **Flip X** multiplies X by -1, and **Mirrored Spot** (a *Vector Compose*) puts the three numbers back together for the box.

    So the box always mirrors the sphere.

    **Take apart, change, put back together.** You'll use this move all over Fabric: on positions, colors, rotations, even whole shapes.
    """

    static let tryThis = """
    ### Try this

    1. In the Inspector's **Published** section, drag **My Number** slowly between 0 and 1. Sphere size, box size and both colors follow one number.
    2. Set it to **0**. The sphere switches off (Visible), and the box shrinks to nothing (Scale 0).
    3. Change the published **Position**'s X. The sphere moves, and the box mirrors it. Try Y too: the box follows, because only X is flipped.
    4. Try wiring My Number straight into the Box's **Scale**. Fabric won't let you: that's your cue to reach for a Compose node.
    5. Values can also come as *lists*. Lesson 08 shows how.
    """
}
