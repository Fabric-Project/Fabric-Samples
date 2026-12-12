import Fabric
import simd

/// The same count drives a Switch and a Gate: many to one above, one to many below.
@MainActor
enum OnePathOfMany: SampleLesson
{
    static let fileName = "04 - One Path of Many.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let beat = sample.add(NumberPulseNode(context: context), column: 0, row: 0, named: "Beat")
        sample.set(beat, "inputPeriod", to: Float(1.5))
        let choice = sample.add(NumberIndexGeneratorNode(context: context, strategy: IndexGeneratorMode.sequential), column: 1, row: 0, named: "0, 1, 2")
        sample.set(choice, "inputSize", to: 3)
        sample.connect(beat, "outputSignal", to: choice, "inputSignal")
        let clock = sample.addClock(rate: 5.0, column: 0, row: 1, named: "Clock")

        let white = sample.addColorMaterial(SampleColors.white, column: 4, row: 6, named: "White")
        let looks = [SampleColors.blue, SampleColors.orange, SampleColors.green].enumerated().map { index, color in
            sample.addColorMaterial(color, column: 4, row: index + 3, named: "Color \(index)")
        }

        // Switch: three movements, one ball
        let pick = sample.add(SwitchNode(context: context, routeCount: 3, portType: .Vector3), column: 3, row: 0, named: "Switch: Pick a Movement")
        let movements = [
            ("Bounce", "vec3(0.6, 0.3 + abs(sin(time)) * 0.45, 0)"),
            ("Slide", "vec3(0.6 + sin(time) * 0.6, 0.5, 0)"),
            ("Circle", "vec3(0.6 + cos(time) * 0.25, 0.5 + sin(time) * 0.25, 0)"),
        ]
        for (index, movement) in movements.enumerated()
        {
            let formula = sample.addMathExpression(movement.1, column: 2, row: index, named: movement.0)
            sample.connect(clock, "outputNumber", to: formula, "time")
            sample.connect(formula, "result", to: pick, "input\(index)")
        }
        let mover = sample.addDot(radius: 0.12, look: white, column: 5, row: 0, named: "One Ball")
        sample.connect(pick, "output", to: mover, "inputPosition")

        // Gate: one movement, three balls
        let wave = sample.addMathExpression("-0.5 + sin(time) * 0.28", column: 2, row: 4, named: "One Movement")
        let send = sample.add(GateNode(context: context, routeCount: 3, portType: .Float), column: 3, row: 4, named: "Gate: Send It to One")
        sample.connect(clock, "outputNumber", to: wave, "time")
        sample.connect(wave, "result", to: send, "input")
        for (index, look) in looks.enumerated()
        {
            let place = sample.add(ComposeVectorNode(context: context, strategy: VectorType.float3), column: 5, row: index + 3, named: "Place \(index)")
            sample.set(place, "inputComponent0", to: Float(index) * 0.5 + 0.1)
            sample.set(place, "inputComponent1", to: Float(-0.5))
            let ball = sample.addDot(radius: 0.12, look: look, at: simd_float3(Float(index) * 0.5 + 0.1, -0.5, 0.0), column: 6, row: index + 3, named: "Ball \(index)")
            sample.connect(send, "output\(index)", to: place, "inputComponent1")
            sample.connect(place, "outputVector", to: ball, "inputPosition")
        }

        sample.connect(choice, "outputIndex", to: pick, "inputIndex")
        sample.connect(choice, "outputIndex", to: send, "inputIndex")

        sample.addText("Switch", look: white, height: 0.2, at: simd_float3(-1.0, 0.5, 0.0), column: 8, row: 0, named: "Switch Label")
        sample.addText("Gate", look: white, height: 0.2, at: simd_float3(-1.0, -0.5, 0.0), column: 8, row: 1, named: "Gate Label")

        sample.publishControl(beat, "inputPeriod", as: "Seconds per Choice")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # One Path of Many

    Think of a railway junction. The same count, 0, 1, 2, works two junctions at once.

    ### Switch: many in, one out

    *Top.* Three movements arrive: a bounce, a slide and a circle. The **Switch** lets one through, so the white ball changes how it moves.

    Use it to **choose**: between movements, pictures, materials or whole scenes.

    ### Gate: one in, many out

    *Bottom.* One movement arrives. The **Gate** sends it to one of three balls. The other two get nothing new, so they **stop where they were**.

    Use it to **send**: one controller, many things to control.

    ### What isn't chosen doesn't run

    Fabric only works out what somebody needs. While the Switch shows **Bounce**, *Slide* and *Circle* aren't even calculated. You can put ten heavy scenes behind a Switch and only pay for one.
    """

    static let tryThis = """
    ### Try this

    1. Unwire **0, 1, 2** from the Switch and type its *Index* by hand.
    2. Open the Switch's settings and add a fourth route. Make a movement for it, and set the size of **0, 1, 2** to 4.
    3. Put a **Trigger** in charge: loud music picks one scene, quiet music another.
    4. Need several in and several out at once? See **Matrix Switch**.
    """
}
