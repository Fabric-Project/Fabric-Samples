import Fabric
import simd

/// A sentence with gaps, filled in by a name, a counter and a comparison.
@MainActor
enum FillInTheBlanks: SampleLesson
{
    static let fileName = "01 - Fill in the Blanks.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let visitorName = sample.add(PassThroughNode<String>(context: context), column: 0, row: 0, named: "Name")
        sample.set(visitorName, "input", to: "Robin")
        let loud = sample.add(StringCaseNode(context: context), column: 1, row: 0, named: "Make It Loud")
        let time = sample.add(CurrentTimeNode(context: context), column: 0, row: 1, named: "Seconds")

        let sentence = sample.add(StringFormatterNode(context: context, formatString: "{name} HAS BEEN HERE\\nFOR {seconds:d} SECONDS"), column: 2, row: 0, named: "The Sentence")
        let length = sample.add(StringLengthNode(context: context), column: 1, row: 2, named: "Count the Letters")
        let detail = sample.add(StringFormatterNode(context: context, formatString: "{name} has {count:d} letters"), column: 2, row: 2, named: "A Detail")

        let white = sample.addColorMaterial(SampleColors.white, column: 2, row: 3, named: "White")
        let gold = sample.addColorMaterial(SampleColors.yellow, column: 2, row: 4, named: "Gold")
        let headline = sample.addText("", look: white, height: 0.22, at: simd_float3(0.0, 0.2, 0.0), column: 3, row: 0, named: "Headline")
        let footnote = sample.addText("", look: gold, height: 0.14, at: simd_float3(0.0, -0.45, 0.0), column: 3, row: 2, named: "Footnote")

        sample.connect(visitorName, "output", to: loud, "inputPort")
        sample.connect(loud, "outputPort", to: sentence, "name")
        sample.connect(time, "outputNumber", to: sentence, "seconds")
        sample.connect(visitorName, "output", to: length, "inputPort")
        sample.connect(visitorName, "output", to: detail, "name")
        sample.connect(length, "outputPort", to: detail, "count")
        sample.connect(sentence, "outputString", to: headline, "inputText")
        sample.connect(detail, "outputString", to: footnote, "inputText")

        sample.publishControl(visitorName, "input", as: "Name")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Fill in the Blanks

    Programmers call a piece of text a **string**: letters on a string, like beads.

    **The Sentence** is a *String Formatter*. Open its settings and you'll see a sentence with gaps:

    `{name} HAS BEEN HERE\\nFOR {seconds:d} SECONDS`

    Every gap becomes an **input**. Wire something in, and it fills the gap.

    ### How should a number look?

    What comes after the `:` says how to write it.

    | Write | Get |
    |---|---|
    | `{n:d}` | 7 |
    | `{n:.2f}` | 7.25 |
    | `{n:03d}` | 007 |
    | `{n}` | Text, just as it is |

    And `\\n` starts a **new line**.

    ### Small helpers

    - **Make It Loud** (*String Case*) changes to capitals.
    - **Count the Letters** (*String Length*) does just that. Spaces count too.
    """

    static let tryThis = """
    ### Try this

    1. Change **Name** in the Inspector.
    2. In **The Sentence**'s settings, change `{seconds:d}` to `{seconds:.1f}`.
    3. Add `{mood}` somewhere. A new input appears. Type into it in the Inspector.
    4. *String Scanner* does the same thing backwards: give it text and a pattern with gaps, and it pulls the values out.
    """
}
