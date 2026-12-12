import Fabric
import simd

/// A sentence cut into words, shown one at a time, and joined up again differently.
@MainActor
enum CutAndJoin: SampleLesson
{
    static let fileName = "02 - Cut and Join.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let sentence = sample.add(PassThroughNode<String>(context: context), column: 0, row: 0, named: "Sentence")
        sample.set(sentence, "input", to: "every word gets its moment")
        let words = sample.add(StringSplitNode(context: context, strategy: StringSplitMode.space), column: 1, row: 0, named: "Cut at Each Space")

        // One word at a time
        let beat = sample.add(NumberPulseNode(context: context), column: 1, row: 2, named: "Beat")
        sample.set(beat, "inputPeriod", to: Float(0.7))
        let howMany = sample.add(ArrayCountNode(context: context, strategy: PortType.String), column: 2, row: 1, named: "How Many Words")
        let whichOne = sample.add(NumberIndexGeneratorNode(context: context, strategy: IndexGeneratorMode.sequential), column: 3, row: 1, named: "Next Word")
        let oneWord = sample.add(ArrayIndexValueNode(context: context, strategy: PortType.String), column: 4, row: 0, named: "Pick That Word")

        // All of them, joined with something else
        let joined = sample.add(StringJoinNode(context: context), column: 4, row: 2, named: "Join with Arrows")
        sample.set(joined, "separatorPort", to: "  →  ")

        let gold = sample.addColorMaterial(SampleColors.yellow, column: 5, row: 1, named: "Gold")
        let white = sample.addColorMaterial(SampleColors.white, column: 5, row: 3, named: "White")
        let bigWord = sample.addText("", look: gold, height: 0.55, at: simd_float3(0.0, 0.15, 0.0), column: 5, row: 0, named: "Big Word")
        let allWords = sample.addText("", look: white, height: 0.1, at: simd_float3(0.0, -0.55, 0.0), column: 5, row: 2, named: "All the Words")

        sample.connect(sentence, "output", to: words, "inputPort")
        sample.connect(words, "outputPort", to: howMany, "inputPort")
        sample.connect(words, "outputPort", to: oneWord, "inputPort")
        sample.connect(words, "outputPort", to: joined, "inputPort")
        sample.connect(beat, "outputSignal", to: whichOne, "inputSignal")
        sample.connect(howMany, "outputPort", to: whichOne, "inputSize")
        sample.connect(whichOne, "outputIndex", to: oneWord, "inputIndexParam")
        sample.connect(oneWord, "outputPort", to: bigWord, "inputText")
        sample.connect(joined, "outputPort", to: allWords, "inputText")

        sample.publishControl(sentence, "input", as: "Sentence")
        sample.publishControl(beat, "inputPeriod", as: "Seconds per Word")
        sample.publishControl(joined, "separatorPort", as: "Put Between Words")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Cut and Join

    **Cut at Each Space** (*String Split*) turns one piece of text into a **list** of words. A list is called an **array**.

    ### One at a time

    1. **Beat** (*Pulse*) gives a nudge every 0.7 seconds.
    2. **Next Word** (*Index Generator*) counts up with every nudge: 0, 1, 2… and starts again at the end. It needs to know how many words there are, so **How Many Words** tells it.
    3. **Pick That Word** (*Array Value at Index*) takes that one out of the list.

    Lists count from **zero**: the first word is number 0.

    ### Back together

    **Join with Arrows** (*String Join*) is the opposite of a split. It glues the list into one piece of text, with anything you like in between.
    """

    static let tryThis = """
    ### Try this

    1. Type a longer **Sentence**. Nothing else needs changing.
    2. Set **Put Between Words** to nothing at all, or to a smiley.
    3. Open **Next Word**'s settings and choose **Shuffle**. Instant poetry.
    4. Put an **Array Reverse** before **Join with Arrows**.
    5. Open **Cut at Each Space**'s settings and choose **Comma** to read lists like `red, green, blue`.
    """
}
