import Fabric
import simd

/// A moving ball, and ghosts that only look where it is when they're told to.
@MainActor
enum SampleAndHold: SampleLesson
{
    static let fileName = "03 - Sample and Hold.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let clock = sample.addClock(rate: 1.3, column: 0, row: 0, named: "Clock")
        let path = sample.addMathExpression("vec3(sin(time) * 1.3, sin(time * 2) * 0.55, 0.05)", column: 1, row: 0, named: "Ball's Path")
        sample.connect(clock, "outputNumber", to: path, "time")
        let ballLook = sample.addColorMaterial(SampleColors.orange, column: 3, row: 0, named: "Ball Color")
        let ball = sample.addDot(radius: 0.09, look: ballLook, column: 4, row: 0, named: "Ball")
        sample.connect(path, "result", to: ball, "inputPosition")

        let period = sample.add(PassThroughNode<Float>(context: context), column: 0, row: 1, named: "Seconds Between Looks")
        sample.set(period, "input", to: Float(1.6))

        // Four ghosts, each looking a quarter of the way further round
        for index in 0..<4
        {
            let row = index + 1
            let look = sample.add(NumberPulseNode(context: context), column: 1, row: row, named: "Look Now \(index + 1)")
            sample.set(look, "inputPhase", to: Float(index) * 0.25)
            let memory = sample.add(SampleAndHoldNode(context: context, strategy: PortType.Vector3), column: 2, row: row, named: "Remember \(index + 1)")
            let color = sample.addColorMaterial(simd_float4(0.1, 0.35, 0.75, 1.0), column: 3, row: row, named: "Ghost Color \(index + 1)")
            let ghost = sample.addDot(radius: 0.09, look: color, column: 4, row: row, named: "Ghost \(index + 1)")

            sample.connect(period, "output", to: look, "inputPeriod")
            sample.connect(path, "result", to: memory, "inputValue")
            sample.connect(look, "outputSignal", to: memory, "inputSample")
            sample.connect(memory, "outputValue", to: ghost, "inputPosition")
        }

        sample.publishControl(period, "input", as: "Seconds Between Looks")
        sample.publishControl(clock, "inputNumber", as: "Ball Speed")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Sample and Hold

    The orange ball never stops. The four blue ghosts mostly stand still. Every so often, one of them looks up, sees where the ball is *right now*, and jumps there.

    **Sample and Hold** is a node with a memory. It has two inputs:

    - **Value**: what to look at. Here, the ball's position.
    - **Sample**: when to look. While it's true, it copies the value. While it's false, it **holds on** to the last one it copied.

    ### Taking turns

    Each ghost has its own *Pulse*, with the same *Period*. Their *Phase* is 0, 0.25, 0.5 and 0.75, so they go off one after the other, evenly spaced.

    ### Why it's handy

    - **Freeze** something at the moment a button is pressed.
    - Turn smooth movement into **steps**.
    - Pick a new random number only **once in a while**, not sixty times a second.

    It can remember any type. Choose which in its settings.
    """

    static let tryThis = """
    ### Try this

    1. Set **Seconds Between Looks** to **0.3**. The ghosts nearly keep up, like a trail.
    2. Wire a **Cursor**'s *Tap* into one ghost's *Sample*, in place of its Pulse. Now it goes to the ball when you click.
    3. Put a **Tween** (set to *Vector 3*) between **Remember 1** and **Ghost 1**, so it glides instead of jumping.
    """
}
