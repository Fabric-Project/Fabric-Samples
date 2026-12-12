import Fabric
import simd

/// A dart that flies along a path, nose first.
@MainActor
enum FaceTheWayYouTravel: SampleLesson
{
    static let fileName = "03 - Face the Way You Travel.fabric"

    /// A place on the loop, with `time` standing for any expression.
    private static func place(at time: String) -> String
    {
        "vec3(sin(\(time)) * 1.2, sin((\(time)) * 2) * 0.5, cos(\(time)) * 0.7)"
    }

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let clock = sample.add(NumberIntegralNode(context: context), column: 0, row: 0, named: "Flying Speed")
        sample.set(clock, "inputNumber", to: Float(0.9))
        let path = sample.addMathExpression("""
        out here = \(place(at: "time"));
        out ahead = \(place(at: "time + 0.05"))
        """, column: 1, row: 0, named: "Here, and a Moment Ahead")

        let noseFirst = OrientationParts.addTipFirst(sample, column: 1, row: 1)
        noseFirst.userName = "Nose First"
        let aim = OrientationParts.addAim(sample, column: 2, row: 0, named: "Look Ahead")

        let shape = OrientationParts.addPointerShape(sample, radius: 0.09, height: 0.32, column: 2, row: 1)
        let look = sample.addPhysicalMaterial(OrientationParts.ballColor, roughness: 0.4, column: 2, row: 2, named: "Dart Look")
        let dart = sample.addMesh(shape, look, column: 3, row: 0, named: "Dart")
        _ = OrientationParts.addLight(sample, column: 3, row: 1)

        // The whole loop, drawn once so you can see the road
        let loop = sample.addMathExpression("[\(place(at: "i * 6.2832 / 200")) for i in 0..<200]", column: 0, row: 3, named: "The Whole Loop")
        let loopStream = sample.add(ArrayToStreamNode(context: context, strategy: PortType.Vector3), column: 1, row: 3, named: "To the Graphics Card")
        let loopPoints = sample.add(ComposePointsNode(context: context), column: 2, row: 3, named: "Loop Points")
        sample.connect(loop, "result", to: loopStream, "inputArray")
        sample.connect(loopStream, "outputStream", to: loopPoints, "inputPositions")
        let line = sample.add(PointsToLineGeometryNode(context: context), column: 3, row: 3, named: "Loop Line")
        sample.set(line, "inputWidth", to: Float(0.012))
        sample.set(line, "inputClosed", to: true)
        let lineColor = sample.addColorMaterial(simd_float4(0.4, 0.45, 0.55, 1.0), column: 3, row: 4, named: "Loop Color")
        let road = sample.addMesh(line, lineColor, column: 4, row: 3, named: "Road")
        sample.set(road, "inputDoubleSided", to: true)
        sample.set(road, "inputCastsShadow", to: false)
        sample.connect(loopPoints, "outputPoints", to: line, "inputPoints")

        sample.connect(clock, "outputNumber", to: path, "time")
        sample.connect(path, "here", to: dart, "inputPosition")
        sample.connect(path, "here", to: aim, "inputPosition")
        sample.connect(path, "ahead", to: aim, "inputTarget")
        sample.connect(noseFirst, "outputOrientation", to: aim, "inputAimOffset")
        sample.connect(aim, "outputOrientation", to: dart, "inputOrientation")

        sample.publishControl(clock, "inputNumber", as: "Flying Speed")
        sample.publishControl(road, "inputVisible", as: "Show the Road")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Face the Way You Travel

    Birds, cars, fish and arrows all point where they're going. There's nothing here to look *at*... so what's the target?

    ### Look at your own future

    The path is an equation: give it a time, and it gives a place. So we ask it **twice**:

    - **here**: where the dart is now.
    - **ahead**: where it'll be in a moment.

    Stand *here*, look *ahead*, and you're facing the way you travel.

    **Nose First** is the same quarter turn as *Look at a Moving Object*, because a cone is built pointing up.

    ### The gray line

    **The Whole Loop** asks the same equation 200 times, once for every step around, and draws a line through the answers.
    """

    static let tryThis = """
    ### Try this

    1. Change `0.05` to `-0.05` in **Here, and a Moment Ahead**. It flies backwards!
    2. Make it `0.8`: it looks so far ahead that it cuts the corners.
    3. Change the path in *both* expressions. Try `cos(time * 3) * 0.7` for the last part.
    4. Make a train: put the dart in an **Iterator** and subtract a bit of time for each car.

    > No equation for your path? If it comes from a cursor or a hand, use an **Array Queue Value** to remember where it was, and look from the old place to the new one.
    """
}
