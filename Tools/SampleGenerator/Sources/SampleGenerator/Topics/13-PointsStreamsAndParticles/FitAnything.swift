import Fabric
import simd

/// A lopsided cloud measured, centered and squeezed into a 1 × 1 × 1 box.
/// From the older "Streams 06 - Fit Anything".
@MainActor
enum FitAnything: SampleLesson
{
    static let fileName = "06 - Fit Anything.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        // The far corner breathes, so the box to fit never stays the same
        let clock = sample.add(CurrentTimeNode(context: context), column: 0, row: 0, named: "Clock")
        let farCorner = sample.addMathExpression("vec3(0.35 + 0.25 * sin(seconds), 0.45 + 0.4 * sin(seconds * 0.7), 0.3)", column: 1, row: 0, named: "Far Corner")
        let cloud = sample.add(RandomStreamNode(context: context, strategy: PortType.Vector3), column: 2, row: 0, named: "Lopsided Cloud")
        sample.set(cloud, "inputCount", to: 3000)
        sample.set(cloud, "inputSeed", to: 5)
        sample.set(cloud, "inputMinimum", to: simd_float3(-0.3, -0.15, 0.0))

        let box = sample.add(StreamBoundsNode(context: context), column: 3, row: 0, named: "Measure the Box")
        let centered = sample.add(StreamMathNode(context: context, sources: ["b": .stream], initialStrategy: PortType.Vector3.rawValue), column: 4, row: 0, named: "Move to the Middle")
        sample.set(centered, "inputOperation", to: "Subtract")
        let safeSize = sample.add(StreamMathNode(context: context, initialStrategy: PortType.Vector3.rawValue), column: 4, row: 1, named: "Never Zero")
        sample.set(safeSize, "inputOperation", to: "Maximum")
        sample.set(safeSize, "inputBValue", to: simd_float3(repeating: 0.0001))
        let fitted = sample.add(StreamMathNode(context: context, sources: ["b": .stream], initialStrategy: PortType.Vector3.rawValue), column: 5, row: 0, named: "Squeeze to 1 × 1 × 1")
        sample.set(fitted, "inputOperation", to: "Divide")

        let after = sample.add(ComposePointsNode(context: context), column: 6, row: 0, named: "Fitted Points")
        sample.addDiscs(at: sample.port(after, "outputPoints"), color: simd_float4(1.0, 0.45, 0.15, 1.0), pointSize: 5.0, column: 7, row: 0, named: "After", position: simd_float3(0.75, 0.0, 0.0))
        let before = sample.add(ComposePointsNode(context: context), column: 6, row: 2, named: "Original Points")
        sample.addDiscs(at: sample.port(before, "outputPoints"), color: simd_float4(0.35, 0.65, 1.0, 1.0), pointSize: 5.0, column: 7, row: 2, named: "Before", position: simd_float3(-0.85, 0.0, 0.0))

        sample.connect(clock, "outputNumber", to: farCorner, "seconds")
        sample.connect(farCorner, "result", to: cloud, "inputMaximum")
        sample.connect(cloud, "outputStream", to: box, "inputPositions")
        sample.connect(cloud, "outputStream", to: centered, "inputA")
        sample.connect(box, "outputCenter", to: centered, "inputB")
        sample.connect(box, "outputSize", to: safeSize, "inputA")
        sample.connect(centered, "outputStream", to: fitted, "inputA")
        sample.connect(safeSize, "outputStream", to: fitted, "inputB")
        sample.connect(fitted, "outputStream", to: after, "inputPositions")
        sample.connect(cloud, "outputStream", to: before, "inputPositions")

        sample.publishControl(cloud, "inputCount", as: "Point Count")
        sample.publishControl(cloud, "inputSeed", as: "Seed")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Fit Anything

    **Left, blue:** a cloud that keeps changing size and isn't centered. **Right, orange:** the same points, always filling the same box.

    Models, tracked faces and scanned shapes arrive at any size, in any place. This is how you bring them all to one standard.

    1. **Measure the Box** (*Stream Bounds*) finds the smallest box that holds every point, and gives its **Center** and **Size**.
    2. **Move to the Middle**: subtract the center.
    3. **Squeeze to 1 × 1 × 1**: divide by the size.

    ### One answer for everybody

    *Center* and *Size* hold **one** value each, and the cloud has thousands. When a stream is too short its last value repeats, so every point is moved by the same center. Nothing ever travels back to the CPU.

    ### Why "Never Zero"?

    A perfectly flat cloud has a size of 0, and dividing by 0 breaks everything. **Never Zero** (*Stream Math*, Maximum) keeps the size just above it.
    """

    static let tryThis = """
    ### Try this

    1. Unwire **Far Corner** and set **Lopsided Cloud**'s *Maximum* by hand. Make it long and thin.
    2. Put a real shape in: **Points on Geometry** gives a *Positions* stream.
    3. Each direction is squeezed on its own, so the shape's proportions change. To keep them, divide by the **largest** of the three sizes: take *Size* apart, and use two **Stream Math** nodes set to *Maximum*.
    """
}
