import Fabric
import simd

/// The pixels of a picture put in order, dark to bright, without losing one.
/// From the older "Streams 04 - Rearrange a Picture", with a test card in place of the camera.
@MainActor
enum RearrangeAPicture: SampleLesson
{
    static let fileName = "04 - Rearrange a Picture.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let clock = sample.add(CurrentTimeNode(context: context), column: 0, row: 0, named: "Clock")
        let picture = sample.addImageEffect("Effects/Generator/Voronoi Cells Noise.metal", column: 1, row: 0, named: "Picture")
        sample.set(picture, "Width", to: 1280)
        sample.set(picture, "Height", to: 720)
        sample.set(picture, "Color", to: true)
        sample.set(picture, "Cellular Jitter", to: Float(1.0))
        sample.set(picture, "Coordinate Transform", to: BlendingTwoImages.scaling(by: 4.0))

        let pixels = sample.add(PointsFromImageNode(context: context), column: 2, row: 0, named: "Pixels to Points")
        sample.set(pixels, "inputStep", to: 4)
        let colors = sample.add(GetPointAttributeNode(context: context), column: 3, row: 0, named: "Their Colors")
        let channels = sample.add(StreamVectorDecomposeNode(context: context, strategy: PortType.Vector4), column: 4, row: 0, named: "Split into R, G, B, A")
        let order = sample.add(StreamSortNode(context: context), column: 5, row: 0, named: "Order by Red")
        let sorted = sample.add(StreamGatherNode(context: context, strategy: PortType.Vector4), column: 6, row: 0, named: "Colors in That Order")
        let recolored = sample.add(SetPointAttributeNode(context: context), column: 7, row: 0, named: "Same Places, New Colors")

        let white = simd_float4(1.0, 1.0, 1.0, 1.0)
        let after = sample.addDiscs(at: sample.port(recolored, "outputPoints"), color: white, pointSize: 4.0, column: 8, row: 0, named: "After", position: simd_float3(0.9, 0.0, 0.0))
        let before = sample.addDiscs(at: sample.port(pixels, "outputPoints"), color: white, pointSize: 4.0, column: 8, row: 2, named: "Before", position: simd_float3(-0.9, 0.0, 0.0))
        for side in [before, after]
        {
            sample.set(side, "inputScale", to: simd_float3(repeating: 0.48))
        }

        sample.connect(clock, "outputNumber", to: picture, "Time")
        sample.connect(picture, "outputImage0", to: pixels, "inputImage")
        sample.connect(pixels, "outputPoints", to: colors, "inputPoints")
        sample.connect(colors, "outputStream", to: channels, "inputStream")
        sample.connect(channels, "outputX", to: order, "inputKeys")
        sample.connect(colors, "outputStream", to: sorted, "inputValues")
        sample.connect(order, "outputIndices", to: sorted, "inputIndices")
        sample.connect(pixels, "outputPoints", to: recolored, "inputPoints")
        sample.connect(sorted, "outputStream", to: recolored, "inputStream")

        sample.publishControl(order, "inputDescending", as: "Most Red First")
        sample.publishControl(pixels, "inputStep", as: "Use Every Nth Pixel")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Rearrange a Picture

    **Left:** a picture. **Right:** the *same pixels*, sorted by how red they are. Nothing added, nothing lost, and it happens every frame.

    ### Sort gives you an order, not a list

    This is the clever bit. Imagine sorting a queue of people by height. You could move the people. Or you could write down the order on a card: "7th, then 2nd, then 5th…"

    **Order by Red** (*Stream Sort*) writes the card. Its output is a list of *which one goes where*.

    **Colors in That Order** (*Stream Gather*) reads the card and fetches each color.

    Why the extra step? Because **one card can rearrange anything**. Sort by redness, then use the same order for colors, sizes and positions, and they all still match.

    ### Color moves, place doesn't

    **Same Places, New Colors** keeps the grid of points as it was and only swaps the colors.
    """

    static let tryThis = """
    ### Try this

    1. Switch on **Most Red First**.
    2. Sort by *Y* (green) or *Z* (blue) instead of *X* (red).
    3. Put a **Camera Provider** or **Movie Provider** in place of **Picture**.
    4. Set **Use Every Nth Pixel** to **16** for chunky mosaics, and raise the *Point Size* in **Dot Look** to fill the gaps.
    5. Sort the *positions* and leave the colors alone. What's different?
    """
}
