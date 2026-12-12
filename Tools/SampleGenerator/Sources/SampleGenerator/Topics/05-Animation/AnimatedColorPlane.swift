import Fabric
import simd

/// One clock, three noises, one color that never repeats.
/// From the older "2a - Animated Color Plane".
@MainActor
enum AnimatedColorPlane: SampleLesson
{
    static let fileName = "01 - Animated Color Plane.fabric"

    /// One lane per color channel. Different frequencies keep the three from moving together.
    static let channels: [(name: String, frequency: Float)] = [
        ("Red", 1.0),
        ("Green", 0.42),
        ("Blue", 0.47),
    ]

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let clock = sample.add(NumberIntegralNode(context: context), column: 0, row: 0, named: "Clock")
        sample.set(clock, "inputNumber", to: Float(1.0))

        let mixedColor = sample.add(ComposeVectorNode(context: context, strategy: VectorType.float4), column: 3, row: 0, named: "Mixed Color")
        sample.set(mixedColor, "inputComponent3", to: Float(1.0))

        for (row, channel) in channels.enumerated()
        {
            let noise = sample.add(GradientNoiseNode(context: context), column: 1, row: row, named: "\(channel.name) Noise")
            sample.set(noise, "inputFrequency", to: channel.frequency)

            let amount = sample.add(NumberRemapNode(context: context), column: 2, row: row, named: "\(channel.name) Amount")
            sample.set(amount, "inputMinNumber", to: Float(-1.0))

            sample.connect(clock, "outputNumber", to: noise, "inputTime")
            sample.connect(noise, "outputNumber", to: amount, "inputNumber")
            sample.connect(amount, "outputNumber", to: mixedColor, "inputComponent\(row)")
        }

        let plane = sample.add(PlaneGeometryNode(context: context), column: 4, row: 1, named: "Plane Shape")
        let look = sample.add(BasicColorMaterialNode(context: context), column: 4, row: 0, named: "Look")
        sample.addMesh(plane, look, column: 5, row: 0, named: "Plane")
        sample.connect(mixedColor, "outputVector", to: look, "inputColor")

        sample.publishControl(clock, "inputNumber", as: "Speed")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Animated Color Plane

    Our first adventure with **time**. Read it left to right:

    **a clock → three wandering numbers → one color → the plane.**

    ### The clock

    **Clock** is a *Number Integral*. It keeps a running total of its input, so an input of **1** grows by 1 every second. That makes its input a **speed**: 2 is twice as fast, 0 is stopped.

    ### Smooth randomness

    **Gradient Noise** is random, but gentle: it wanders between about -1 and 1 without ever jumping. Each lane wanders at its own *Frequency*, so the three never move in step.

    ### Fitting the range

    Colors want numbers from 0 to 1, and noise gives -1 to 1. **Number Remap** stretches one range onto the other.

    ### Four numbers, one color

    **Vector Compose** bundles four numbers into one value: red, green, blue, and *alpha* (how solid it is). Alpha stays at 1.
    """

    static let tryThis = """
    ### Try this

    1. Change **Speed**. Set it to **0**, then back to **1**: the color carries on from where it stopped.
    2. Set **Red Amount**'s *Output Max* to **0**. No more red.
    3. Set **Blue Amount**'s *Output Min* to **0.8** to keep everything bluish.
    4. Wire **Red Noise** into **Plane**'s position: you'll need a *Vector Compose* set to **Vector 3**.
    """
}
