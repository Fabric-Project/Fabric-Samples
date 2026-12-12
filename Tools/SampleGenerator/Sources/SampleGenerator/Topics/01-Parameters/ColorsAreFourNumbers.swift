import Fabric
import simd

/// Three bars for red, green and blue, and the color they make together.
@MainActor
enum ColorsAreFourNumbers: SampleLesson
{
    static let fileName = "03 - Colors Are Four Numbers.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let mix = sample.add(MakeColorNode(context: context), column: 3, row: 0, named: "Mix the Color")
        let mixedLook = sample.addColorMaterial(SampleColors.white, column: 4, row: 0, named: "Mixed Color")
        sample.addDot(radius: 0.6, look: mixedLook, at: simd_float3(0.75, 0.0, 0.0), column: 5, row: 0, named: "Mixed Dot")
        sample.connect(mix, "outputColor", to: mixedLook, "inputColor")

        let barShape = sample.addBox(width: 0.28, height: 1.0, depth: 0.02, column: 2, row: 0, named: "Bar Shape")
        let channels: [(name: String, inlet: String, color: simd_float4, seconds: Float)] = [
            ("Red", "inputR", simd_float4(1.0, 0.1, 0.1, 1.0), 5.0),
            ("Green", "inputG", simd_float4(0.1, 0.9, 0.2, 1.0), 7.0),
            ("Blue", "inputB", simd_float4(0.15, 0.3, 1.0, 1.0), 11.0),
        ]
        for (index, channel) in channels.enumerated()
        {
            let row = index + 1
            let across = -1.35 + Float(index) * 0.45
            let amount = sample.add(NumberLFONode(context: context), column: 0, row: row, named: "\(channel.name) Amount")
            sample.set(amount, "inputPeriod", to: channel.seconds)

            // A bar grows from its middle, so it is lifted by half its height to stand on the floor
            let place = sample.addMathExpression("out spot = vec3(\(across), -0.6 + amount * 0.6, 0); out size = vec3(1, max(amount * 1.2, 0.01), 1)", column: 1, row: row, named: "\(channel.name) Bar Size")
            let look = sample.addColorMaterial(channel.color, column: 2, row: row, named: "\(channel.name) Only")
            let bar = sample.addMesh(barShape, look, column: 3, row: row, named: "\(channel.name) Bar")

            sample.connect(amount, "outputValue", to: mix, channel.inlet)
            sample.connect(amount, "outputValue", to: place, "amount")
            sample.connect(place, "spot", to: bar, "inputPosition")
            sample.connect(place, "size", to: bar, "inputScale")
            sample.publishControl(amount, "inputPeriod", as: "\(channel.name) Seconds")
        }

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Colors Are Four Numbers

    A screen makes every color from three lights: **red**, **green** and **blue**. Each goes from **0** (off) to **1** (full). The bars show how much of each is on, and the big dot shows the mix.

    ### A few recipes

    | Red | Green | Blue | Makes |
    |---|---|---|---|
    | 1 | 1 | 0 | Yellow |
    | 0 | 1 | 1 | Cyan |
    | 1 | 0 | 1 | Magenta |
    | 1 | 1 | 1 | White |
    | 0.5 | 0.5 | 0.5 | Grey |

    Surprised that red and green make yellow? Paint gets *darker* as you mix it. Light gets *brighter*.

    ### The fourth number

    **Alpha** is how solid a color is: 1 is solid, 0 is invisible. It's 1 here.

    ### Building a color

    **Mix the Color** is a *Color From RGBA*. Four separate numbers go in, and one Color comes out. The three **LFO** nodes feeding it take 5, 7 and 11 seconds, so the same mix takes over six minutes to come round again.
    """

    static let tryThis = """
    ### Try this

    1. Unwire **Red Amount** from **Mix the Color**, click **Mix the Color**, and set *R* by hand.
    2. Set *A* to **0.3**. On black, it looks darker. That's the background showing through.
    3. Set all three times to the same number of seconds. The dot now only shows greys. Why?
    4. Wire one amount into all three inputs, through a *Number Math* each, to tint the greys.
    """
}
