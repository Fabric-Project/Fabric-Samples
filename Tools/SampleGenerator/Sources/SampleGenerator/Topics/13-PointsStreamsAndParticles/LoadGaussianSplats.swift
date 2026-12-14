import Fabric
import simd

/// Gaussian splats from a file, sorted back to front for a camera that circles them.
@MainActor
enum LoadGaussianSplats: SampleLesson
{
    static let fileName = "16 - Load Gaussian Splats.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        // The camera circles the splats: turn round, then back away
        let around = sample.addClock(rate: 20.0, column: 0, row: 1, named: "Circle (Degrees per Second)")
        let angle = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 1, row: 1, named: "Circle Angle")
        sample.set(angle, "inputX", to: Float(-15.0))
        let turn = sample.add(RotateTransformNode(context: context), column: 2, row: 1, named: "1. Turn Round")
        let back = sample.add(TranslateTransformNode(context: context), column: 3, row: 1, named: "2. Step Back")
        sample.set(back, "inputTranslation", to: simd_float3(0.0, 0.0, 5.0))
        let place = sample.add(DecomposeTransformNode(context: context, strategy: TransformCompositionMode.trs), column: 4, row: 1, named: "Where That Ends Up")
        let camera = sample.add(PerspectiveCameraNode(context: context), column: 7, row: 1, named: "Camera")
        sample.connect(around, "outputNumber", to: angle, "inputY")
        sample.connect(angle, "outputOrientation", to: turn, "inputRotation")
        sample.connect(turn, "outputTransform", to: back, "inputTransform")
        sample.connect(back, "outputTransform", to: place, "inputTransform")
        sample.connect(place, "outputTranslation", to: camera, "inputPosition")
        sample.connect(place, "outputRotation", to: camera, "inputOrientation")

        let loader = sample.add(GaussianSplatLoaderNode(context: context), column: 4, row: 0, named: "Splat File")
        sample.set(loader, "inputFilePath", to: SampleAssets.knotSplats)
        let sort = sample.add(PointsSortNode(context: context), column: 5, row: 0, named: "Furthest First")
        let shape = sample.add(SplatGeometryNode(context: context), column: 6, row: 0, named: "Splat Shapes")
        let look = sample.add(GaussianSplatMaterialNode(context: context), column: 6, row: 1, named: "Splat Look")
        let splats = sample.addMesh(shape, look, column: 7, row: 0, named: "Splats")
        sample.set(splats, "inputCastsShadow", to: false)
        sample.connect(loader, "outputPoints", to: sort, "inputPoints")
        sample.connect(place, "outputTranslation", to: sort, "inputCameraPosition")
        sample.connect(loader, "outputPoints", to: shape, "inputPoints")
        sample.connect(sort, "outputOrder", to: shape, "inputOrder")

        sample.publishControl(loader, "inputFilePath", as: "Splat File")
        sample.publishControl(around, "inputNumber", as: "Circle Speed")
        sample.publishControl(back, "inputTranslation", as: "Step Back")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Load Gaussian Splats

    A **Gaussian splat** is a soft, see-through blob. Each has its own size, direction, color and opacity. Pile up enough of them and you get a photo you can walk around in.

    1. **Splat File** (*Gaussian Splat Loader*) reads `.ply`, `.splat`, `.spz` and `.sog` files, as **Points**.
    2. **Furthest First** (*Points Sort*) works out the order to draw them in.
    3. **Splat Shapes** (*Splat Geometry*) gives every splat a small card facing you.
    4. **Splat Look** (*Gaussian Splat Material*) paints the soft blob on it.

    ### Why sort?

    See-through things must be painted from back to front, like layers of coloured glass. Where "back" is depends on where you stand, so the **Camera**'s position goes into the sort too.

    That's why the camera circles the splats here, and not the other way round: the sort expects the camera in the splats' own space.
    """

    static let tryThis = """
    ### Try this

    1. Unplug **Furthest First** from **Splat Shapes**. The far side now shows through the near side.
    2. Lower *Splat Scale* in **Splat Look** to see the separate blobs.
    3. Choose your own capture in **Splat File**, and turn on the loader's *Center & Fit* to bring it into view.
    4. Choose `knot.sog` from the same folder: it's the same knot, in less than half the space.

    > **Moving splats** work too: load a `.trigsbin` or `.splat4d` file and wire a clock into the loader's *Time*.
    """
}
