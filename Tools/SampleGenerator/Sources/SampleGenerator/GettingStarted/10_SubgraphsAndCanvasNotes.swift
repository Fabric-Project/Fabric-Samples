import Foundation
import Fabric
import simd

/// Lesson 10: the same ten-node "breathing" effect twice. At the bottom it's
/// scattered across the canvas; at the top it's packed into a Sub Graph with
/// four named ports, using the same call the editor's "Embed Selection In…" makes.
@MainActor
enum SubgraphsAndCanvasNotes: SampleLesson
{
    static let fileName = "10 - Subgraphs and Canvas Notes.fabric"

    /// The ten nodes of the breathing effect, and the four ports it shares
    /// with the rest of the graph.
    struct BreathingEffect
    {
        let nodes: [Node]
        let speedInlet: Node
        let amountInlet: Node
        let sizeOutlet: Node
        let colorOutlet: Node
    }

    /// Where the messy copy starts: below the tidy grid, clear of it.
    static let messyOrigin = CGPoint(x: 0, y: 1000)

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        // Top: the tidy way. Two knobs, the effect packed into one box, one cool-colored ball.
        // Each copy has its own everything, so no wire joins the two.
        let tidyGeometry = sample.add(SphereGeometryNode(context: context), column: 2, row: 0, named: "Right Sphere")
        sample.set(tidyGeometry, "inputRadius", to: Float(0.35))

        let tidySpeed = addKnob(sample, named: "Speed", value: 2.0, column: 0, row: 0)
        let tidyAmount = addKnob(sample, named: "Amount", value: 0.25, column: 0, row: 1)
        let tidy = addBreathingEffect(sample, blue: 0.9)
        let tidyLook = sample.add(BasicColorMaterialNode(context: context), column: 2, row: 1, named: "Right Look")
        let tidyBall = sample.add(MeshNode(context: context), column: 3, row: 0, named: "Right Ball")
        sample.set(tidyBall, "inputPosition", to: simd_float3(0.7, 0.0, 0.0))
        wire(sample, tidy, speed: tidySpeed, amount: tidyAmount, look: tidyLook, ball: tidyBall, geometry: tidyGeometry)

        // Name the four ports that cross the edge; the Sub Graph shows these names.
        sample.port(tidy.speedInlet, "inputNumber2").publishedName = "Speed"
        sample.port(tidy.amountInlet, "inputNumber2").publishedName = "Amount"
        sample.port(tidy.sizeOutlet, "outputVector").publishedName = "Size"
        sample.port(tidy.colorOutlet, "outputColor").publishedName = "Color"

        // Exactly what selecting the ten nodes and choosing Embed Selection In… > Sub Graph does:
        // every wire that crosses the edge becomes a published port on the new node.
        do
        {
            let packed = try sample.graph.createSubgraph(from: tidy.nodes, centeredOn: tidy.nodes[0], usingClass: SubgraphNode.self)
            packed.userName = "Breathing"
            sample.place(packed, column: 1, row: 0)
            sample.note(insideNote, .below, inside: packed)
        }
        catch
        {
            fatalError("Could not pack the tidy copy into a Sub Graph: \(error)")
        }

        // Bottom: the messy way. The same ten nodes, deliberately scattered, and a warm-colored ball.
        let messyGeometry = sample.add(SphereGeometryNode(context: context), at: messyPoint(1580, 280), named: "Left Sphere")
        sample.set(messyGeometry, "inputRadius", to: Float(0.35))

        let messySpeed = addKnob(sample, named: "Speed", value: 2.0, column: 0, row: 0)
        let messyAmount = addKnob(sample, named: "Amount", value: 0.25, column: 0, row: 0)
        let messy = addBreathingEffect(sample, blue: 0.15)
        let messyLook = sample.add(BasicColorMaterialNode(context: context), at: messyPoint(1240, 420), named: "Left Look")
        let messyBall = sample.add(MeshNode(context: context), at: messyPoint(1320, 60), named: "Left Ball")
        sample.set(messyBall, "inputPosition", to: simd_float3(-0.7, 0.0, 0.0))
        wire(sample, messy, speed: messySpeed, amount: messyAmount, look: messyLook, ball: messyBall, geometry: messyGeometry)

        let scatteredPoints = [
            messyPoint(80, 160), messyPoint(560, 40), messyPoint(240, 480), messyPoint(820, 300), messyPoint(420, 250),
            messyPoint(1000, 90), messyPoint(620, 600), messyPoint(60, 740), messyPoint(900, 560), messyPoint(330, 860),
        ]
        for (node, point) in zip(messy.nodes, scatteredPoints)
        {
            sample.pin(node, at: point)
        }
        sample.pin(messySpeed, at: messyPoint(700, 800))
        sample.pin(messyAmount, at: messyPoint(1100, 760))

        sample.publishControl(tidySpeed, "input", as: "Speed")
        sample.publishControl(tidyAmount, "input", as: "Amount")

        sample.note(introduction, .left)
        sample.note(messyNote, .left)
        sample.note(tidyNote, .right)
        sample.note(tryThis, .right)

        return sample
    }

    static func messyPoint(_ x: CGFloat, _ y: CGFloat) -> CGPoint
    {
        CGPoint(x: messyOrigin.x + x, y: messyOrigin.y + y)
    }

    /// A named number to turn: a Float Passthrough, the simplest "knob" Fabric has.
    static func addKnob(_ sample: SampleBuilder, named friendlyName: String, value: Float, column: Int, row: Int) -> PassThroughNode<Float>
    {
        let knob = sample.add(PassThroughNode<Float>(context: sample.context), column: column, row: row, named: friendlyName)
        sample.set(knob, "input", to: value)
        return knob
    }

    /// Ten nodes: a sine wave over time becomes a size that swells and shrinks,
    /// and a color that brightens and shifts in step with it. Their grid cells
    /// are the tidy layout they keep inside the Sub Graph. `blue` is the
    /// color's fixed blue, so each copy's ball has its own hue.
    static func addBreathingEffect(_ sample: SampleBuilder, blue: Float) -> BreathingEffect
    {
        let context = sample.context

        let time = sample.add(CurrentTimeNode(context: context), column: 0, row: 0)

        let timesSpeed = sample.add(NumberBinaryOperator(context: context), column: 1, row: 0, named: "× Speed")
        sample.set(timesSpeed, "inputParam", to: "Multiply")

        let wave = sample.add(NumberUnaryOperator(context: context), column: 2, row: 0, named: "Wave")
        sample.set(wave, "inputParam", to: "Sine")

        let timesAmount = sample.add(NumberBinaryOperator(context: context), column: 3, row: 0, named: "× Amount")
        sample.set(timesAmount, "inputParam", to: "Multiply")

        let plusOne = sample.add(NumberBinaryOperator(context: context), column: 4, row: 0, named: "+ 1")
        sample.set(plusOne, "inputParam", to: "Add")
        sample.set(plusOne, "inputNumber2", to: Float(1.0))

        let size = sample.add(ComposeVectorNode(context: context, strategy: VectorType.float3), column: 5, row: 0, named: "Same Size Every Way")

        let brightness = sample.add(NumberRemapNode(context: context), column: 3, row: 1, named: "Wave to Brightness")
        sample.set(brightness, "inputMinNumber", to: Float(-1.0))
        sample.set(brightness, "inputMaxNumber", to: Float(1.0))
        sample.set(brightness, "inputNewMinNumber", to: Float(0.35))
        sample.set(brightness, "inputNewMaxNumber", to: Float(1.0))

        let offbeat = sample.add(NumberUnaryOperator(context: context), column: 2, row: 2, named: "Offbeat Wave")
        sample.set(offbeat, "inputParam", to: "Cosine")

        let tint = sample.add(NumberRemapNode(context: context), column: 3, row: 2, named: "Wave to Tint")
        sample.set(tint, "inputMinNumber", to: Float(-1.0))
        sample.set(tint, "inputMaxNumber", to: Float(1.0))
        sample.set(tint, "inputNewMinNumber", to: Float(0.2))
        sample.set(tint, "inputNewMaxNumber", to: Float(0.7))

        let color = sample.add(MakeColorNode(context: context), column: 4, row: 1, named: "Mix Color")
        sample.set(color, "inputB", to: blue)

        sample.connect(time, "outputNumber", to: timesSpeed, "inputNumber1")
        sample.connect(timesSpeed, "outputNumber", to: wave, "inputNumber")
        sample.connect(timesSpeed, "outputNumber", to: offbeat, "inputNumber")
        sample.connect(wave, "outputNumber", to: timesAmount, "inputNumber1")
        sample.connect(timesAmount, "outputNumber", to: plusOne, "inputNumber1")
        sample.connect(plusOne, "outputNumber", to: size, "inputComponent0")
        sample.connect(plusOne, "outputNumber", to: size, "inputComponent1")
        sample.connect(plusOne, "outputNumber", to: size, "inputComponent2")
        sample.connect(wave, "outputNumber", to: brightness, "inputNumber")
        sample.connect(offbeat, "outputNumber", to: tint, "inputNumber")
        sample.connect(brightness, "outputNumber", to: color, "inputR")
        sample.connect(tint, "outputNumber", to: color, "inputG")

        return BreathingEffect(nodes: [time, timesSpeed, wave, timesAmount, plusOne, size, brightness, offbeat, tint, color],
                               speedInlet: timesSpeed,
                               amountInlet: timesAmount,
                               sizeOutlet: size,
                               colorOutlet: color)
    }

    /// The wires that cross the effect's edge: two knobs in, size and color out.
    static func wire(_ sample: SampleBuilder, _ effect: BreathingEffect, speed: Node, amount: Node, look: Node, ball: Node, geometry: Node)
    {
        sample.connect(speed, "output", to: effect.speedInlet, "inputNumber2")
        sample.connect(amount, "output", to: effect.amountInlet, "inputNumber2")
        sample.connect(effect.sizeOutlet, "outputVector", to: ball, "inputScale")
        sample.connect(effect.colorOutlet, "outputColor", to: look, "inputColor")
        sample.connect(look, "outputMaterial", to: ball, "inputMaterial")
        sample.connect(geometry, "outputGeometry", to: ball, "inputGeometry")
    }

    static let introduction = """
    # 10 · Keeping Graphs Tidy

    Both balls do exactly the same thing: they breathe, swelling and glowing in a slow rhythm. Each is made of the same ten nodes.

    They're two completely separate graphs on one canvas: the **cool** ball on the right comes from the tidy graph at the top, the **warm** ball on the left from the messy graph at the bottom. The only difference is how they're **organised**.

    ### Sub Graphs: a box of nodes

    A **Sub Graph** is a node with a graph inside it. **Breathing**, at the top, holds all ten nodes. Double-click it to step in.

    From outside you only see what matters: two inputs, **Speed** and **Amount**, and two outputs, **Size** and **Color**. Those are **published ports**: holes in the box's wall where wires go in and out.

    ### Make your own

    1. Select a group of nodes: drag a box around them, or Shift-click.
    2. Right-click one of them and choose **Embed Selection In… → Sub Graph**.
    3. Every wire that crossed the edge of your selection becomes a published port, automatically.
    4. Double-click the new node's title to give it a good name.

    ### Notes: leave yourself a message

    You're reading one! Right-click empty canvas and choose **New Note**. Notes understand **Markdown**:

    - `# Big title`, `### Smaller title`
    - `**bold**` and `*italic*`
    - `- bullet points` and `1. numbered lists`

    Future-you will thank you. So will anyone you share your graph with.
    """

    static let messyNote = """
    ### 😵 The messy way

    Down at the bottom, driving the warm ball on the left: wires crossing, nodes scattered every which way, no notes.

    It works! But try figuring out which number makes the ball bigger. Now imagine it's 200 nodes.
    """

    static let tidyNote = """
    ### ✨ The tidy way

    Two knobs, one **Breathing** box, one cool ball on the right. You can tell what it does without opening anything.

    Inside, the ten nodes sit in neat rows, left to right, in the order the signal flows. And every node has a name that says what it does, like *× Speed*, *Wave to Brightness*, *Mix Color*.

    **Good names are the cheapest documentation there is.** Double-click any node's title to rename it.
    """

    static let tryThis = """
    ### Try this

    1. Change **Speed** and **Amount** in the Inspector's **Published** section. They drive the cool ball on the right. One knob each, no hunting.
    2. Select **Breathing**, then copy and paste it. Wire the copy into a third ball: a reusable building block!
    3. Tidy the messy copy yourself: select its ten nodes (everything between its knobs and *Left Look* / *Left Ball*) and embed them in a Sub Graph.
    4. Add a New Note to any earlier lesson explaining it in your own words.
    """

    static let insideNote = """
    ### Inside Breathing

    Time goes in at the left, gets sped up, turned into a wave, and comes out as a **Size** (top row) and a **Color** (the rows below).

    The two knobs outside arrive here through the published **Speed** and **Amount** ports.
    """
}
