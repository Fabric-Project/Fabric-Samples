import Fabric
import simd

/// A point walking round a circle, and the two waves hiding inside its walk.
@MainActor
enum SineAndCosineMakeCircles: SampleLesson
{
    static let fileName = "03 - Sine and Cosine Make Circles.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let angle = sample.addClock(rate: 1.2, column: 0, row: 0, named: "Angle (Radians)")
        let cosine = sample.add(NumberUnaryOperator(context: context), column: 1, row: 0, named: "Cosine")
        sample.set(cosine, "inputParam", to: "Cosine")
        let sine = sample.add(NumberUnaryOperator(context: context), column: 1, row: 1, named: "Sine")
        sample.set(sine, "inputParam", to: "Sine")
        sample.connect(angle, "outputNumber", to: cosine, "inputNumber")
        sample.connect(angle, "outputNumber", to: sine, "inputNumber")

        // The circle the point walks on
        let ring = sample.add(PointsRingNode(context: context), column: 2, row: 4, named: "Circle")
        sample.set(ring, "inputCount", to: 96)
        sample.set(ring, "inputRadius", to: Float(0.6))
        sample.addLine(through: sample.port(ring, "outputPoints"), color: SampleColors.grey, width: 0.012, column: 3, row: 4, named: "Circle Line", position: simd_float3(0.0, 0.1, 0.0))
        // The same two numbers, used together and apart
        let walkers: [(name: String, formula: String, waves: [String], color: simd_float4, radius: Float)] = [
            ("On the Circle", "vec3(cosine * 0.6, sine * 0.6 + 0.1, 0.01)", ["cosine", "sine"], SampleColors.white, 0.07),
            ("Cosine Only", "vec3(cosine * 0.6, -0.72, 0.01)", ["cosine"], SampleColors.blue, 0.05),
            ("Sine Only", "vec3(-0.85, sine * 0.6 + 0.1, 0.01)", ["sine"], SampleColors.orange, 0.05),
        ]
        for (row, walker) in walkers.enumerated()
        {
            let place = sample.addMathExpression(walker.formula, column: 2, row: row, named: "\(walker.name) Place")
            let look = sample.addColorMaterial(walker.color, column: 3, row: row, named: "\(walker.name) Color")
            let dot = sample.addDot(radius: walker.radius, look: look, column: 4, row: row, named: walker.name)
            for (wave, name) in [(cosine, "cosine"), (sine, "sine")] where walker.waves.contains(name)
            {
                sample.connect(wave, "outputNumber", to: place, name)
            }
            sample.connect(place, "result", to: dot, "inputPosition")
        }

        sample.publishControl(angle, "inputNumber", as: "Speed (Radians per Second)")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Sine and Cosine Make Circles

    Watch the **white** dot go round. Now watch only its shadow on the floor: the **blue** dot slides left and right. Watch only its height: the **orange** dot slides up and down.

    That's all sine and cosine are. Give them an **angle**, and they tell you where you'd be on a circle:

    - **Cosine** says how far *across*.
    - **Sine** says how far *up*.

    Both go smoothly between **-1** and **1**, slow at the ends and fast in the middle. That's why they're everywhere: breathing, swinging, floating, waves.

    ### Bigger circles

    The answers are for a circle of size 1. Multiply both by **0.6** and the circle is 0.6 units across from its middle.

    ### Radians

    These nodes measure angles in **radians**. One full turn is about **6.28**, which is 2 × π. Fabric's *Orientation* nodes use **degrees**, where one full turn is 360. Mixing them up is the number one reason things spin like mad.
    """

    static let tryThis = """
    ### Try this

    1. In **On the Circle Place**, change the first `0.6` to `1.2`. A circle with two different sizes is an **ellipse**.
    2. Wire **Sine** into *both* inputs there. Now it only moves on a slanted line. A circle needs the two to be *out of step*.
    3. Change `sine` to `sin(angle * 2)`, and wire **Angle** into the new input. You've drawn a figure of eight.
    4. Use **Cosine** for X and **Sine** for Z instead, and things go round *each other*, like planets.
    """
}
