import Fabric
import simd

/// One number, wired straight into places that want text, a whole number and
/// true or false. Each shows what it turned into.
@MainActor
enum TurningOneTypeIntoAnother: SampleLesson
{
    static let fileName = "02 - Turning One Type into Another.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let drift = sample.add(NumberLFONode(context: context), column: 0, row: 0, named: "Up and Down")
        sample.set(drift, "inputWaveform", to: "Triangle")
        sample.set(drift, "inputPeriod", to: Float(12.0))
        let number = sample.add(NumberRemapNode(context: context), column: 1, row: 0, named: "The Number")
        sample.set(number, "inputNewMinNumber", to: Float(-2.0))
        sample.set(number, "inputNewMaxNumber", to: Float(4.0))

        let white = sample.addColorMaterial(SampleColors.white, column: 3, row: 4, named: "White")
        let gold = sample.addColorMaterial(SampleColors.yellow, column: 3, row: 5, named: "Gold")

        let wholeNumber = sample.add(PassThroughNode<Int>(context: context), column: 2, row: 1, named: "As a Whole Number")
        let trueOrFalse = sample.add(PassThroughNode<Bool>(context: context), column: 2, row: 2, named: "As True or False")
        let tidy = sample.add(StringFormatterNode(context: context, formatString: "{number:.1f} units"), column: 2, row: 3, named: "As Tidy Text")

        let rows: [(title: String, source: Node, outlet: String)] = [
            ("Number", number, "outputNumber"),
            ("Whole Number", wholeNumber, "output"),
            ("True or False", trueOrFalse, "output"),
            ("Tidy Text", tidy, "outputString"),
        ]
        for (row, line) in rows.enumerated()
        {
            let height = 0.66 - Float(row) * 0.44
            let value = sample.addText("", look: gold, height: 0.24, at: simd_float3(0.6, height, 0.0), column: 4, row: row, named: line.title)
            sample.addText(line.title, look: white, height: 0.13, at: simd_float3(-0.9, height, 0.0), column: 6, row: row, named: "\(line.title) Label")
            sample.connect(line.source, line.outlet, to: value, "inputText")
        }

        sample.connect(drift, "outputValue", to: number, "inputNumber")
        sample.connect(number, "outputNumber", to: wholeNumber, "input")
        sample.connect(number, "outputNumber", to: trueOrFalse, "input")
        sample.connect(number, "outputNumber", to: tidy, "number")

        sample.publishControl(drift, "inputPeriod", as: "Seconds per Trip")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Turning One Type into Another

    **The Number** drifts between -2 and 4. Its wire goes to four places, and three of them don't want a plain number. Fabric converts it on the way in.

    ### What each one gets

    - **Number → Text**: every digit, written out. Text inputs take any simple value.
    - **Number → Whole Number**: everything after the decimal point is cut off. 2.9 becomes **2**, not 3.
    - **Number → True or False**: more than 0 is **true**. 0 and below is **false**.
    - **Tidy Text** is different. It uses a *String Formatter* to choose how many digits to show, and adds a word.

    ### When Fabric won't convert

    A single number can't become a Vector, a Color or an Orientation by itself, because Fabric can't know which part you meant. For those, reach for a **Compose** node: *Vector Compose*, *Color From RGBA*, *Orientation Compose*.

    Going the other way, a **Decompose** node takes one apart.
    """

    static let tryThis = """
    ### Try this

    1. Watch **Whole Number** near zero. It stays 0 all the way from -0.9 to 0.9.
    2. Want proper rounding? Put a **Round Number** between **The Number** and **As a Whole Number**. It has *Round*, *Floor* and *Ceil*.
    3. Open **As Tidy Text**'s settings and change `.1f` to `.3f`.
    4. Try to wire **The Number** into a Mesh's *Position*. Fabric says no: that's your cue for a *Vector Compose*.
    """
}
