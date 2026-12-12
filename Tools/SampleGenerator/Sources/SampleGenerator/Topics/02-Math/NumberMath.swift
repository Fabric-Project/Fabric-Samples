import Fabric
import simd

/// Add, subtract, multiply and divide, written out as sums that keep changing.
@MainActor
enum NumberMath: SampleLesson
{
    static let fileName = "01 - Number Math.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let numberA = sample.add(PassThroughNode<Float>(context: context), column: 1, row: 0, named: "A")
        sample.set(numberA, "input", to: Float(6.0))
        let drift = sample.add(NumberLFONode(context: context), column: 0, row: 1, named: "Up and Down")
        sample.set(drift, "inputWaveform", to: "Triangle")
        sample.set(drift, "inputPeriod", to: Float(16.0))
        let numberB = sample.add(NumberRemapNode(context: context), column: 1, row: 1, named: "B")
        sample.set(numberB, "inputNewMinNumber", to: Float(0.0))
        sample.set(numberB, "inputNewMaxNumber", to: Float(4.0))
        sample.connect(drift, "outputValue", to: numberB, "inputNumber")

        let white = sample.addColorMaterial(SampleColors.white, column: 3, row: 4, named: "White")
        let operations: [(name: String, sign: String)] = [("Add", "+"), ("Subtract", "−"), ("Multiply", "×"), ("Divide", "÷")]
        for (row, operation) in operations.enumerated()
        {
            let math = sample.add(NumberBinaryOperator(context: context), column: 2, row: row, named: "A \(operation.sign) B")
            sample.set(math, "inputParam", to: operation.name)
            let sum = sample.add(StringFormatterNode(context: context, formatString: "{a:.1f}  \(operation.sign)  {b:.1f}  =  {answer:.1f}"), column: 3, row: row, named: "\(operation.name) as Words")
            let line = sample.addText("", look: white, height: 0.24, at: simd_float3(0.0, 0.66 - Float(row) * 0.44, 0.0), column: 4, row: row, named: operation.name)

            sample.connect(numberA, "output", to: math, "inputNumber1")
            sample.connect(numberB, "outputNumber", to: math, "inputNumber2")
            sample.connect(numberA, "output", to: sum, "a")
            sample.connect(numberB, "outputNumber", to: sum, "b")
            sample.connect(math, "outputNumber", to: sum, "answer")
            sample.connect(sum, "outputString", to: line, "inputText")
        }

        sample.publishControl(numberA, "input", as: "A")
        sample.publishControl(numberB, "inputNewMaxNumber", as: "Biggest B")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Number Math

    **Number Math** takes two numbers and gives back one. Pick what it does with its *Operator*.

    The four rows use the same **A** and **B**. A stays put. B drifts between 0 and 4.

    ### What they're good for

    - **Add** and **Subtract** *move* things: add 1 to X and everything shifts right.
    - **Multiply** and **Divide** *scale* things: multiply by 2 and everything doubles. Multiply by **-1** and it flips over.

    ### The other four

    - **Minimum** and **Maximum** give the smaller or the bigger one. *Maximum* with 0 means "never go below zero".
    - **Modulo** is what's left after dividing: 7 Modulo 3 is **1**. Great for things that go round and round.
    - **Power** multiplies a number by itself: 3 Power 2 is 3 × 3.

    ### Dividing by zero

    You can't share something between nobody. Fabric gives **0** rather than breaking. Watch the last row when B reaches 0.
    """

    static let tryThis = """
    ### Try this

    1. Change **A** in the Inspector.
    2. Click **A + B** and change its *Operator* to **Maximum**. (The words will still say +. Change those in the settings of **Add as Words**.)
    3. Doing more than one sum? A **Math Expression** takes a whole formula, like `(a + b) / 2`, in one node.
    """
}
