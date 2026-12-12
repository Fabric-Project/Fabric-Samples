import Fabric
import simd

/// The first document anyone opens: three nodes and a tour of the editor.
/// From the older "1a - Getting Started".
@MainActor
enum WelcomeToFabric: SampleLesson
{
    static let fileName = "00 - Welcome to Fabric.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let words = sample.add(TesselatedTextGeometryNode(context: sample.context), column: 0, row: 0, named: "Words")
        sample.set(words, "inputText", to: "Welcome!")

        let color = sample.addColorMaterial(simd_float4(1.0, 1.0, 1.0, 1.0), column: 0, row: 1, named: "Color")

        let sign = sample.addMesh(words, color, column: 1, row: 0, named: "Sign")
        sample.set(sign, "inputScale", to: simd_float3(repeating: 0.3))

        sample.publishControl(words, "inputText", as: "Text")
        sample.publishControl(color, "inputColor", as: "Color")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Welcome to Fabric

    There's a lot of ground to cover, but don't worry, we'll take it one step at a time!

    ### The interface

    The Fabric Editor has four areas:

    1. The **Canvas** is what you're looking at now. **Nodes** and **Notes** (like this one) live here.
    2. The **Sidebar**, on the left, lists every node you can add, and you can search it. Toggle it from the toolbar's top left button.
    3. The **Inspector**, on the right, shows the values of the node you select, and the controls this document has published. Toggle it from the toolbar's top right button.
    4. The **Viewer** is the second window. It shows what your graph draws. Resize it, or put it full screen on another display.

    Swipe to move around the canvas, and pinch to zoom.

    ### How Fabric works

    A **node** is a small machine: things go in on the left, work happens, and things come out on the right. Wire nodes together and you have a **graph**.

    The dots on a node are its **ports**, and their color tells you what they carry. Numbers, words and other simple values are grey. Images, geometry and materials each have a color of their own. Mostly, you connect like with like.

    This graph has three nodes:

    - **Words** makes a shape.
    - **Color** says what its surface looks like.
    - **Sign** is a *Mesh*. It puts the two together and draws them.

    [Learn more about nodes and data types](https://github.com/Fabric-Project/Fabric/blob/main/ARCHITECTURE.md), or [browse every node](https://github.com/Fabric-Project/Fabric/blob/main/NODES.md).
    """

    static let tryThis = """
    ### Try this

    1. In the Inspector's **Published** section, change **Text** to your name.
    2. Change **Color**.
    3. Click **Sign** and change its *Position* and *Scale* in the Inspector.
    4. Click **Words** and pick another *Font*.

    Click around, connect things, break them. *Undo* always works.
    """
}
