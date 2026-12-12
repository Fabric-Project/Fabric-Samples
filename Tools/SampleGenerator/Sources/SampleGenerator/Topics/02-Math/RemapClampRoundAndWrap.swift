import Fabric
import simd

/// One drifting number, drawn as it is, stretched, held back, stepped and wrapped.
@MainActor
enum RemapClampRoundAndWrap: SampleLesson
{
    static let fileName = "02 - Remap, Clamp, Round and Wrap.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let drift = sample.add(NumberLFONode(context: context), column: 0, row: 0, named: "0 to 1 and Back")
        sample.set(drift, "inputWaveform", to: "Triangle")
        sample.set(drift, "inputPeriod", to: Float(8.0))

        // Remap: 0–1 becomes -1.5 to 1.5. Everything below starts from this.
        let remap = sample.add(NumberRemapNode(context: context), column: 1, row: 1, named: "Stretch to -1.5 to 1.5")
        sample.set(remap, "inputNewMinNumber", to: Float(-1.5))
        sample.set(remap, "inputNewMaxNumber", to: Float(1.5))

        let clamp = sample.add(NumberClampNode(context: context), column: 2, row: 2, named: "Stay Within -0.5 to 0.5")
        sample.set(clamp, "inputMinNumber", to: Float(-0.5))
        sample.set(clamp, "inputMaxNumber", to: Float(0.5))

        let round = sample.add(NumberRoundNode(context: context), column: 2, row: 3, named: "Nearest Whole Number")
        let wrap = sample.addMathExpression("wrap(number, 0.5)", column: 2, row: 4, named: "Start Again Every 0.5")

        let white = sample.addColorMaterial(SampleColors.white, column: 4, row: 5, named: "White")
        let trackLook = sample.addColorMaterial(SampleColors.grey, column: 4, row: 6, named: "Track Look")
        let trackShape = sample.addBox(width: 3.0, height: 0.01, depth: 0.01, column: 5, row: 5, named: "Track Shape")

        let lanes: [(title: String, source: Node, outlet: String, color: simd_float4)] = [
            ("0 to 1", drift, "outputValue", SampleColors.white),
            ("Remap", remap, "outputNumber", SampleColors.blue),
            ("Clamp", clamp, "outputNumber", SampleColors.orange),
            ("Round", round, "outputNumber", SampleColors.green),
            ("Wrap", wrap, "result", SampleColors.pink),
        ]
        for (row, lane) in lanes.enumerated()
        {
            let height = 0.72 - Float(row) * 0.38
            sample.addMesh(trackShape, trackLook, column: 9, row: row, named: "\(lane.title) Track", at: simd_float3(0.0, height, -0.02))
            sample.addText(lane.title, look: white, height: 0.09, at: simd_float3(-1.3, height + 0.11, 0.0), column: 7, row: row, named: "\(lane.title) Label")

            let place = sample.addMathExpression("vec3(number, \(height), 0)", column: 3, row: row, named: "Along the \(lane.title) Track")
            let look = sample.addColorMaterial(lane.color, column: 4, row: row, named: "\(lane.title) Color")
            let dot = sample.addDot(radius: 0.06, look: look, column: 5, row: row, named: "\(lane.title) Dot")
            sample.connect(lane.source, lane.outlet, to: place, "number")
            sample.connect(place, "result", to: dot, "inputPosition")
        }

        sample.connect(drift, "outputValue", to: remap, "inputNumber")
        sample.connect(remap, "outputNumber", to: clamp, "inputNumber")
        sample.connect(remap, "outputNumber", to: round, "inputNumber")
        sample.connect(remap, "outputNumber", to: wrap, "number")

        sample.publishControl(drift, "inputPeriod", as: "Seconds per Trip")
        sample.publishControl(clamp, "inputMaxNumber", as: "Clamp Maximum")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Remap, Clamp, Round and Wrap

    Five dots, one number. Each dot's left-to-right place *is* the number, so you can see what each step does to it.

    - **0 to 1** is the number as the **LFO** makes it. It only uses a third of the track.
    - **Remap** stretches it to fit: 0 becomes -1.5, 1 becomes 1.5, and everything between lands between.
    - **Clamp** lets it move freely, but only inside limits. At the edge it **waits**.
    - **Round** jumps to the nearest whole number, so it only ever stands in a few places.
    - **Wrap** starts again from 0 each time it reaches 0.5.

    ### When to use which

    - Need a different *range*? **Remap**.
    - Need a *safety rail*? **Clamp**.
    - Need *steps*, like stairs or picking from a list? **Round**.
    - Need it to *repeat*, like the hands of a clock? **Wrap**.

    The last four all take the remapped number, so you can compare them directly.
    """

    static let tryThis = """
    ### Try this

    1. Set **Clamp Maximum** to **1.2**.
    2. Click **Nearest Whole Number** and try *Floor* and *Ceil*. Floor always goes left, Ceil always goes right.
    3. Want steps of a half? Multiply by 2 *before* rounding, and divide by 2 *after*.
    4. Swap the Remap's two *Output* values. The dot runs the other way.
    """
}
