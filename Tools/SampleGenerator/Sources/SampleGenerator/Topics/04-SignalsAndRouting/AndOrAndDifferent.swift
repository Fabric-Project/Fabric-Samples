import Fabric
import simd

/// Two blinking switches and four lamps, each with its own rule.
@MainActor
enum AndOrAndDifferent: SampleLesson
{
    static let fileName = "05 - And, Or and Different.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context
        let white = sample.addColorMaterial(SampleColors.white, column: 3, row: 6, named: "White")
        let dim = sample.addColorMaterial(SampleColors.grey, column: 3, row: 7, named: "Dim")

        // A blinks every 2 seconds and B every 4, so they go through every combination
        var switches: [Node] = []
        for (row, blink) in [(name: "A", seconds: Float(2.0)), (name: "B", seconds: Float(4.0))].enumerated()
        {
            let source = sample.add(NumberLFONode(context: context), column: 0, row: row, named: "Blink \(blink.name)")
            sample.set(source, "inputWaveform", to: "Square")
            sample.set(source, "inputPeriod", to: blink.seconds)
            let isOn = sample.add(PassThroughNode<Bool>(context: context), column: 1, row: row, named: blink.name)
            sample.connect(source, "outputValue", to: isOn, "input")
            sample.publishControl(source, "inputPeriod", as: "\(blink.name) Seconds")
            switches.append(isOn)
        }

        let lamps: [(title: String, source: Node, outlet: String, spot: simd_float3)] = [
            ("A", switches[0], "output", simd_float3(-0.45, 0.5, 0.0)),
            ("B", switches[1], "output", simd_float3(0.45, 0.5, 0.0)),
        ] + [("And", "A and B"), ("Or", "A or B"), ("Equals", "The same"), ("NotEquals", "Different")].enumerated().map { index, rule in
            let logic = sample.add(BooleanLogicNode(context: context), column: 2, row: index + 2, named: rule.1)
            sample.set(logic, "inputParam", to: rule.0)
            sample.connect(switches[0], "output", to: logic, "inputBool1")
            sample.connect(switches[1], "output", to: logic, "inputBool2")
            return (rule.1, logic, "outputBool", simd_float3(-1.2 + Float(index) * 0.8, -0.35, 0.0))
        }

        for (row, lamp) in lamps.enumerated()
        {
            let look = sample.addColorMaterial(row < 2 ? SampleColors.blue : SampleColors.yellow, column: 3, row: row, named: "\(lamp.title) Light")
            let lit = sample.addDot(radius: 0.16, look: look, at: lamp.spot + simd_float3(0.0, 0.0, 0.02), column: 4, row: row, named: "\(lamp.title) Lamp")
            sample.connect(lamp.source, lamp.outlet, to: lit, "inputVisible")
            sample.addDot(radius: 0.19, look: dim, at: lamp.spot, column: 6, row: row, named: "\(lamp.title) Socket")
            sample.addText(lamp.title, look: white, height: 0.12, at: lamp.spot - simd_float3(0.0, 0.32, 0.0), column: 8, row: row, named: "\(lamp.title) Label")
        }

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # And, Or and Different

    **A** and **B** blink on and off. Below them are four lamps, and each follows a **rule** about the two.

    | A | B | A and B | A or B | The same | Different |
    |---|---|---|---|---|---|
    | off | off | off | off | **on** | off |
    | **on** | off | off | **on** | off | **on** |
    | off | **on** | off | **on** | off | **on** |
    | **on** | **on** | **on** | **on** | **on** | off |

    All four are the same node, *Boolean Logic Comparisons*, with a different *Operator*. "Boolean" is just the name for true-or-false, after a man called George Boole.

    ### Say it out loud

    Good rules read like sentences:

    - Flash if there's a beat **and** the lights are low.
    - Wake up if someone's close **or** they're talking.
    - Two light switches on one staircase: the lamp is on when they're **different**.
    """

    static let tryThis = """
    ### Try this

    1. Set **A Seconds** to **3**. The pattern takes longer to repeat.
    2. Make an opposite: choose *Equals* and leave *Bool B* off. Whatever A is, you get the other one.
    3. Chain two together: "(A and B) or C".
    4. Wire **A or B** into a **Switch**'s *Index*. Off is 0, on is 1.
    """
}
