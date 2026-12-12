import Fabric
import simd

/// Six kinds of value, each changing one thing you can see.
@MainActor
enum TheBasicTypes: SampleLesson
{
    static let fileName = "01 - The Basic Types.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context
        let words = sample.addColorMaterial(SampleColors.white, column: 0, row: 6, named: "White")

        // Number: how big a ball is
        let ballShape = sample.addSphere(radius: 0.22, column: 0, row: 0, named: "Ball Shape")
        let ballLook = sample.addColorMaterial(SampleColors.blue, column: 1, row: 0, named: "Ball Look")
        sample.addMesh(ballShape, ballLook, column: 2, row: 0, named: "Ball", at: simd_float3(-1.1, 0.5, 0.0))

        // True or false: whether a box shows
        let boxShape = sample.addBox(width: 0.36, height: 0.36, depth: 0.1, column: 0, row: 1, named: "Box Shape")
        let boxLook = sample.addColorMaterial(SampleColors.green, column: 1, row: 1, named: "Box Look")
        let box = sample.addMesh(boxShape, boxLook, column: 2, row: 1, named: "Box", at: simd_float3(0.0, 0.5, 0.0))

        // Whole number: how many sides. A prism stands on its end, so it is tipped to face us.
        let sidesShape = sample.add(PrismGeometryNode(context: context), column: 0, row: 2, named: "Shape with Sides")
        sample.set(sidesShape, "inputSides", to: 5)
        sample.set(sidesShape, "inputRadius", to: Float(0.24))
        sample.set(sidesShape, "inputHeight", to: Float(0.05))
        let sidesLook = sample.addColorMaterial(SampleColors.yellow, column: 1, row: 2, named: "Sides Look")
        let faceUs = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 1, row: 6, named: "Face Us")
        sample.set(faceUs, "inputX", to: Float(90.0))
        let sides = sample.addMesh(sidesShape, sidesLook, column: 2, row: 2, named: "Sides", at: simd_float3(1.1, 0.5, 0.0))
        sample.connect(faceUs, "outputOrientation", to: sides, "inputOrientation")

        // Text: what a sign says
        let sign = sample.addText("Hello!", look: words, height: 0.2, at: simd_float3(-1.1, -0.45, 0.0), column: 1, row: 3, named: "Sign")

        // Color: how a dot looks
        let colorLook = sample.addColorMaterial(SampleColors.pink, column: 0, row: 4, named: "Dot Color")
        sample.addDot(radius: 0.22, look: colorLook, at: simd_float3(0.0, -0.45, 0.0), column: 1, row: 4, named: "Dot")

        // Vector 3: where a small ball is
        let moverShape = sample.addSphere(radius: 0.08, column: 0, row: 5, named: "Small Ball Shape")
        let moverLook = sample.addColorMaterial(SampleColors.orange, column: 1, row: 5, named: "Small Ball Look")
        let mover = sample.addMesh(moverShape, moverLook, column: 2, row: 5, named: "Small Ball", at: simd_float3(1.1, -0.45, 0.0))

        let labels: [(words: String, spot: simd_float3)] = [
            ("Number", simd_float3(-1.1, 0.12, 0.0)),
            ("True or False", simd_float3(0.0, 0.12, 0.0)),
            ("Whole Number", simd_float3(1.1, 0.12, 0.0)),
            ("Text", simd_float3(-1.1, -0.83, 0.0)),
            ("Color", simd_float3(0.0, -0.83, 0.0)),
            ("Vector 3", simd_float3(1.1, -0.83, 0.0)),
        ]
        for (row, label) in labels.enumerated()
        {
            sample.addText(label.words, look: words, height: 0.09, at: label.spot, column: 3, row: row, named: "\(label.words) Label")
        }

        sample.publishControl(ballShape, "inputRadius", as: "Number")
        sample.publishControl(box, "inputVisible", as: "True or False")
        sample.publishControl(sidesShape, "inputSides", as: "Whole Number")
        sample.publishControl(sign, "inputText", as: "Text")
        sample.publishControl(colorLook, "inputColor", as: "Color")
        sample.publishControl(mover, "inputPosition", as: "Vector 3")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # The Basic Types

    Every setting on every node is a **parameter**, and each one holds one **type** of value. These six cover nearly everything you'll type or drag.

    | Type | What it holds | Here it sets |
    |---|---|---|
    | **Number** (Float) | Any number: 0.22, -3, 100 | How big the ball is |
    | **True or False** (Bool) | On or off | Whether the box shows |
    | **Whole Number** (Int) | Counting numbers: 3, 4, 5 | How many sides |
    | **Text** (String) | Letters, words, emoji | What the sign says |
    | **Color** | Red, Green, Blue, Alpha | How the dot looks |
    | **Vector 3** | Three numbers: X, Y, Z | Where the small ball is |

    ### Why have types at all?

    So things can't go wrong in silly ways. Nothing can have 4.7 sides, and no shape can be "blue" wide. The type tells Fabric what makes sense, and tells you what to expect.

    ### A few more you'll meet

    - **Vector 2** and **Vector 4**: two or four numbers together.
    - **Orientation**: which way something is turned.
    - **Transform**: position, turn and size, all in one.
    - **Image**, **Geometry**, **Material**: not numbers at all, but whole objects. Their ports have colors of their own.
    """

    static let tryThis = """
    ### Try this

    All six are in the Inspector's **Published** section.

    1. Set **Whole Number** to **3**, then **8**, then **40**. When does it start to look like a circle?
    2. Put an emoji in **Text**. Some fonts can draw it, some can't.
    3. Change only **Y** in **Vector 3**.
    4. Find each one on the canvas: click **Ball Shape** to see where *Number* really lives.
    """
}
