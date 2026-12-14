import Fabric
import simd

/// A scanned shape from a file, drawn as dots in its own colors and turned slowly.
@MainActor
enum LoadAPointCloud: SampleLesson
{
    static let fileName = "15 - Load a Point Cloud.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let loader = sample.add(PointLoaderNode(context: context), column: 1, row: 0, named: "Point Cloud File")
        sample.set(loader, "inputFilePath", to: SampleAssets.torusPointCloud)
        let turn = sample.addClock(rate: 20.0, column: 0, row: 1, named: "Turn (Degrees per Second)")
        let angle = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 1, row: 1, named: "Turn Angle")
        sample.set(angle, "inputX", to: Float(35.0))
        sample.connect(turn, "outputNumber", to: angle, "inputY")

        let cloud = sample.addDiscs(at: loader.outputPoints, color: SampleColors.white, pointSize: 6.0, column: 2, row: 0, named: "Cloud")
        sample.set(cloud, "inputScale", to: simd_float3(repeating: 0.65))
        sample.connect(angle, "outputOrientation", to: cloud, "inputOrientation")

        sample.publishControl(loader, "inputFilePath", as: "Point Cloud")
        sample.publishControl(loader, "inputOrientation", as: "Which Way Is Up")
        sample.publishControl(turn, "inputNumber", as: "Turn Speed")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Load a Point Cloud

    A 3D scanner doesn't see triangles. It measures thousands of separate spots, and saves them as a **point cloud**.

    1. **Point Cloud File** (*Point Loader*) reads one. It opens `.ply`, `.pcd`, `.xyz` and `.pts` files.
    2. **Points to Dots** says: draw each one as a point.
    3. **Dot Look** makes each point a round disc.

    The colors come from the file. White in **Dot Look** leaves them as they are.

    ### It's ordinary Points

    What comes out is the same **Points** every other node here uses. Sort them, move them or take them apart with **Points Decompose**.
    """

    static let tryThis = """
    ### Try this

    1. Change *Point Size* in **Dot Look**.
    2. Choose your own scan in **Point Cloud**. You can also drag one onto the canvas.
    3. Is your scan out of view? Turn on the loader's *Center & Fit*. Lying on its side? Set **Which Way Is Up** to **Z Up**.
    4. Choose `torus.pcd` from the same folder: it's the same ring, saved Z up.

    > **Huge file?** In the loader's Settings, set *Execution Policy* to **Asynchronous**. The picture keeps moving while it loads.
    """
}
