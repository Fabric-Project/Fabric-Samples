import Fabric
import simd

/// A wobbling level, a line it has to cross, and a lamp that comes on when it does.
@MainActor
enum FromALevelToASignal: SampleLesson
{
    static let fileName = "02 - From a Level to a Signal.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let clock = sample.addClock(rate: 1.0, column: 0, row: 0, named: "Clock")
        let level = sample.addMathExpression("saturate(0.5 + 0.42 * sin(time * 1.5) + 0.07 * sin(time * 17))", column: 1, row: 0, named: "Shaky Level")
        sample.connect(clock, "outputNumber", to: level, "time")

        let onLine = sample.add(PassThroughNode<Float>(context: context), column: 1, row: 1, named: "On Above")
        sample.set(onLine, "input", to: Float(0.75))
        let offLine = sample.add(PassThroughNode<Float>(context: context), column: 1, row: 2, named: "Off Below")
        sample.set(offLine, "input", to: Float(0.45))

        let simple = sample.add(NumberLogicOperator(context: context), column: 2, row: 0, named: "Simple: Above the Line?")
        sample.set(simple, "inputParam", to: "GreaterThan")
        let steady = sample.add(NumberTriggerNode(context: context), column: 2, row: 1, named: "Steady: Trigger")

        // The level, as a bar standing on the floor, with the two lines drawn across it
        let barSize = sample.addMathExpression("out spot = vec3(-1.1, level * 0.7 - 0.7, 0); out size = vec3(1, max(level * 1.4, 0.01), 1)", column: 2, row: 3, named: "Bar Size")
        let barShape = sample.addBox(width: 0.4, height: 1.0, depth: 0.02, column: 3, row: 3, named: "Bar Shape")
        let blue = sample.addColorMaterial(SampleColors.blue, column: 3, row: 4, named: "Blue")
        let bar = sample.addMesh(barShape, blue, column: 4, row: 3, named: "Level Bar")
        sample.connect(level, "result", to: barSize, "level")
        sample.connect(barSize, "spot", to: bar, "inputPosition")
        sample.connect(barSize, "size", to: bar, "inputScale")

        let lineShape = sample.addBox(width: 0.7, height: 0.012, depth: 0.02, column: 3, row: 5, named: "Line Shape")
        let white = sample.addColorMaterial(SampleColors.white, column: 3, row: 6, named: "White")
        for (row, line) in [(5, onLine), (6, offLine)]
        {
            let place = sample.addMathExpression("vec3(-1.1, level * 1.4 - 0.7, 0.03)", column: 2, row: row, named: "Line Height")
            let mesh = sample.addMesh(lineShape, white, column: 4, row: row, named: row == 5 ? "On Line" : "Off Line")
            sample.connect(line, "output", to: place, "level")
            sample.connect(place, "result", to: mesh, "inputPosition")
        }

        // One lamp each: always a dim ring, with a bright dot that only shows when it's on
        let dim = sample.addColorMaterial(SampleColors.grey, column: 4, row: 7, named: "Dim")
        for (row, lamp) in [(0, (name: "Simple", source: simple as Node, outlet: "outputResult", across: Float(0.0))),
                            (1, (name: "Steady", source: steady as Node, outlet: "outputValue", across: Float(0.95)))]
        {
            let look = sample.addColorMaterial(row == 0 ? SampleColors.orange : SampleColors.green, column: 3, row: row, named: "\(lamp.name) Color")
            let lit = sample.addDot(radius: 0.27, look: look, at: simd_float3(lamp.across, 0.1, 0.02), column: 4, row: row, named: "\(lamp.name) Lamp")
            sample.connect(lamp.source, lamp.outlet, to: lit, "inputVisible")
            sample.addDot(radius: 0.31, look: dim, at: simd_float3(lamp.across, 0.1, 0.0), column: 6, row: row, named: "\(lamp.name) Socket")
            sample.addText(lamp.name, look: white, height: 0.13, at: simd_float3(lamp.across, -0.45, 0.0), column: 8, row: row, named: "\(lamp.name) Label")
        }

        sample.connect(level, "result", to: simple, "inputNumber1")
        sample.connect(onLine, "output", to: simple, "inputNumber2")
        sample.connect(level, "result", to: steady, "inputTarget")
        sample.connect(onLine, "output", to: steady, "inputTriggerThreshold")
        sample.connect(offLine, "output", to: steady, "inputReleaseThreshold")

        sample.publishControl(onLine, "input", as: "On Above")
        sample.publishControl(offLine, "input", as: "Off Below")
        sample.publishControl(steady, "inputMinDurationSecs", as: "Stay On at Least (secs)")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # From a Level to a Signal

    The loudness of music, the distance to a hand, the light in a room: real things give you a **level** that drifts up and down. Often you want a plain **yes or no**: *is it loud enough?*

    ### The simple way

    **Simple** (*Number Comparison*) asks: is the level above the top line? Watch the orange lamp as the level climbs past it. Real levels **shake**, so near the line it goes yes-no-yes-no, and the lamp **flickers**.

    ### The steady way

    **Steady** (*Trigger*) uses **two** lines. It comes on when the level rises above the *top* line, and stays on until it falls below the *bottom* one. A small shake can't cross both, so there's no flicker.

    Your heating works like this too. Otherwise it would switch on and off all day.

    ### At least this long

    **Stay On at Least** keeps the lamp on for a moment, even after a very short spike. It's good for flashes you want people to notice.
    """

    static let tryThis = """
    ### Try this

    1. Set **Off Below** to the same number as **On Above**. Now both lamps flicker.
    2. Set **On Above** to **0.2**. They're on nearly all the time.
    3. Set **Stay On at Least** to **3**.
    4. Make it listen: put an **Audio Spectrum** in place of **Shaky Level**, and take one value from its list with an **Array Value at Index**.
    """
}
