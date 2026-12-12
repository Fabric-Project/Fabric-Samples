import Fabric
import simd

/// Lesson 03: where things are. Nothing moves: labelled dots at round numbers,
/// and one ball whose position is the only control.
@MainActor
enum CoordinateSystem: SampleLesson
{
    static let fileName = "03 - The Coordinate System.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        // The X and Y axes: two long, thin boxes through the middle
        let redLook = sample.addColorMaterial(simd_float4(1.0, 0.25, 0.25, 1.0), column: 0, row: 0, named: "X Is Red")
        let acrossShape = sample.addBox(width: 3.0, height: 0.012, depth: 0.012, column: 1, row: 0, named: "X Axis Shape")
        sample.addMesh(acrossShape, redLook, column: 2, row: 0, named: "X Axis")

        let greenLook = sample.addColorMaterial(SampleColors.green, column: 0, row: 1, named: "Y Is Green")
        let upShape = sample.addBox(width: 0.012, height: 1.9, depth: 0.012, column: 1, row: 1, named: "Y Axis Shape")
        sample.addMesh(upShape, greenLook, column: 2, row: 1, named: "Y Axis")

        // Five dots at places worth remembering, each with its position written beside it
        let white = sample.addColorMaterial(SampleColors.white, column: 0, row: 2, named: "White")
        let dotShape = sample.add(CircleGeometryNode(context: context), column: 1, row: 2, named: "Dot Shape")
        sample.set(dotShape, "inputSize", to: Float(0.03))
        let places: [(name: String, spot: simd_float3)] = [
            ("Middle", simd_float3(0.0, 0.0, 0.0)),
            ("Right", simd_float3(1.0, 0.0, 0.0)),
            ("Left", simd_float3(-1.0, 0.0, 0.0)),
            ("Up", simd_float3(0.0, 0.8, 0.0)),
            ("Down", simd_float3(0.0, -0.8, 0.0)),
        ]
        for (index, place) in places.enumerated()
        {
            sample.addMesh(dotShape, white, column: 2, row: index + 2, named: "\(place.name) Dot", at: place.spot)
            let words = "\(place.name) (\(place.spot.x.formatted()), \(place.spot.y.formatted()), 0)"
            sample.addText(words, look: white, height: 0.075, at: place.spot + simd_float3(0.3, 0.075, 0.0), column: 3, row: index + 2, named: "\(place.name) Label")
        }

        // The one thing to move
        let ballShape = sample.addSphere(radius: 0.1, column: 0, row: 7, named: "Ball Shape")
        let ballLook = sample.add(BasicDiffuseMaterialNode(context: context), column: 1, row: 7, named: "Ball Look")
        sample.set(ballLook, "inputColor", to: SampleColors.orange)
        let ball = sample.addMesh(ballShape, ballLook, column: 2, row: 7, named: "Ball", at: simd_float3(0.5, 0.5, 0.0))
        let light = sample.add(DirectionalLightNode(context: context), column: 2, row: 8, named: "Light")
        sample.set(light, "inputPosition", to: simd_float3(1.0, 2.0, 5.0))
        sample.set(light, "inputIntensity", to: Float(2.0))

        sample.publishControl(ball, "inputPosition", as: "Ball Position")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # 03 · Where Is It?

    Every object has a **Position**: three numbers called **X**, **Y** and **Z**.

    - **X** is left and right. Bigger goes **right**. *(the red line)*
    - **Y** is down and up. Bigger goes **up**. *(the green line)*
    - **Z** is far and near. Bigger comes **toward you**, out of the screen.

    ### Zero is the middle

    **(0, 0, 0)** is the exact middle of the view. So going left or down needs a **minus**: -1 is as far left as 1 is right.

    ### How big is 1?

    Fabric's distances are **units**. They aren't pixels, inches or centimeters, just units.

    In the starting view, the window is **2 units tall**: the top edge is Y = 1 and the bottom edge is Y = -1. Make the window bigger and it's still 2 units tall, so your scene fits any screen. How *wide* it is depends on the window's shape: about 3.5 units for a wide screen.

    ### Read the labels

    The white dots are ordinary Meshes, placed at the positions written next to them. Click one on the canvas and look at its *Position*.
    """

    static let tryThis = """
    ### Try this

    Use **Ball Position** in the Inspector's *Published* section.

    1. Set it to **(1, 0, 0)**. The ball lands on the *Right* dot.
    2. Put it on the *Down* dot. Which number needs a minus?
    3. Set it to **(0, 0, 2)**. It looks bigger, but it only came closer.
    4. Set it to **(0, 0, -5)**. Now it's far away.
    5. Set it to **(0, 0, 5)**. Where did it go? Your eye is at about Z = 3.7, so the ball is *behind* you.

    Ready for things that turn and carry each other around? See the **Transforms** topic.
    """
}
