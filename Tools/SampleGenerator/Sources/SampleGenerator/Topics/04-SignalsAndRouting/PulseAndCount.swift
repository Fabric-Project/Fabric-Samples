import Fabric
import simd

/// A steady beat that steps along a row of eight, the way a drum machine does.
@MainActor
enum PulseAndCount: SampleLesson
{
    static let fileName = "01 - Pulse and Count.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let beat = sample.add(NumberPulseNode(context: context), column: 0, row: 0, named: "Beat")
        sample.set(beat, "inputPeriod", to: Float(0.5))
        let step = sample.add(NumberIndexGeneratorNode(context: context, strategy: IndexGeneratorMode.sequential), column: 1, row: 0, named: "Count the Beats")
        sample.set(step, "inputSize", to: 8)
        sample.connect(beat, "outputSignal", to: step, "inputSignal")

        // Eight dim boxes, and one bright one that stands wherever the count says
        let boxShape = sample.addBox(width: 0.32, height: 0.32, depth: 0.02, column: 3, row: 1, named: "Box Shape")
        let dimLook = sample.addColorMaterial(SampleColors.grey, column: 3, row: 2, named: "Dim")
        for index in 0..<8
        {
            sample.addMesh(boxShape, dimLook, column: 5, row: index, named: "Box \(index)", at: simd_float3((Float(index) - 3.5) * 0.4, 0.0, 0.0))
        }
        let place = sample.addMathExpression("vec3((step - 3.5) * 0.4, 0, 0.02)", column: 2, row: 0, named: "Stand on That Box")
        let brightLook = sample.addColorMaterial(SampleColors.orange, column: 3, row: 0, named: "Bright")
        let marker = sample.addMesh(boxShape, brightLook, column: 4, row: 0, named: "Marker")
        sample.connect(step, "outputIndex", to: place, "step")
        sample.connect(place, "result", to: marker, "inputPosition")

        let white = sample.addColorMaterial(SampleColors.white, column: 2, row: 4, named: "White")
        let readout = sample.addText("", look: white, height: 0.3, at: simd_float3(0.0, -0.55, 0.0), column: 3, row: 4, named: "Number")
        sample.connect(step, "outputIndex", to: readout, "inputText")

        sample.publishControl(beat, "inputPeriod", as: "Seconds per Beat")
        sample.publishControl(step, "inputSize", as: "Steps")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Pulse and Count

    Most wires carry a value that's always there, like a position. A **signal** is different. It means "**now!**", and then it's gone.

    **Beat** (*Pulse*) sends a signal every half second. For one single frame its output is **true**, and then it's false again until the next.

    ### Counting signals

    **Count the Beats** (*Index Generator*) adds one each time a signal arrives. After 7 comes 0, because its *Size* is 8.

    0, 1, 2, 3, 4, 5, 6, 7, 0, 1…

    ### From a count to anything

    A count is just a number, so it can do any job a number can. Here it moves a bright box along the row. It could also pick a color, a picture, a word or a scene. This is how every drum machine and slide show works.
    """

    static let tryThis = """
    ### Try this

    1. Change **Seconds per Beat**. (120 beats per minute is 0.5.)
    2. Set **Steps** to **3**.
    3. Open **Count the Beats**'s settings and try *Shuffle*: every box once, in a new order each time.
    4. Add a second **Pulse** with the same *Period* and a *Phase* of **0.5**. It beats exactly in between.
    """
}
