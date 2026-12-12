import Fabric
import simd

/// Topic 4's corner detector packed into one node with two plugs and a knob.
/// From the older "5a - Determinant Of Hessians Subgraph".
@MainActor
enum DeterminantOfHessiansSubgraph: SampleLesson
{
    static let fileName = "03 - Determinant of Hessians Sub Graph.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let camera = CameraAndImageProcessing.addCamera(sample, column: 0, row: 0)
        let reach = sample.add(PassThroughNode<Float>(context: sample.context), column: 0, row: 1, named: "Reach")
        sample.set(reach, "input", to: Float(4.0))

        let packed = sample.add(SubgraphNode(context: sample.context), column: 1, row: 0, named: "Corner Detector")
        let detector = DeterminantOfHessians.addDetector(sample, firstColumn: 0, inside: packed)
        let pictureInlet = sample.publish(detector.image, "input", as: "Picture", from: packed)
        let reachInlet = sample.publish(detector.reach, "input", as: "Reach", from: packed)
        let cornersOutlet = sample.publish(detector.result, "outputImage0", as: "Corners", from: packed)

        let screen = CameraAndImageProcessing.addScreen(sample, column: 2, row: 0)

        sample.connect(sample.port(camera, "outputTexturePort"), to: pictureInlet)
        sample.connect(sample.port(reach, "output"), to: reachInlet)
        sample.connect(cornersOutlet, to: sample.port(screen, "inputImage"))

        sample.publishControl(reach, "input", as: "Reach (pixels)")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)
        sample.note(insideNote, .below, inside: packed)

        return sample
    }

    static let introduction = """
    # Determinant of Hessians, Packed Up

    This does exactly what *Determinant of Hessians* in *Image and Video Processing* does. Same nodes, same wires. But from here it's **one node**, and it has a name that says what it's for.

    Double-click **Corner Detector** to step inside.

    ### What shows on the outside

    A **Sub Graph** hides everything except the ports you **publish**. This one shows three:

    - **Picture** goes in.
    - **Reach** is the one knob worth touching.
    - **Corners** comes out.

    To publish a port, right-click it inside the Sub Graph and choose *Publish*. Give it a clear name: that's all anyone outside will see.

    ### Why bother?

    You can read the main graph at a glance. You can copy the box and use it twice. And you can improve the inside without touching anything outside.

    \(CameraAndImageProcessing.cameraHelp)
    """

    static let tryThis = """
    ### Try this

    1. Duplicate **Corner Detector** and wire the first one's *Corners* into the second one's *Picture*.
    2. Step inside, right-click **Slope X**'s *Image* output and publish it. Step back out: there's a new port.
    3. Make your own: go to the *Image and Video Processing* version, select the middle nodes, right-click, and choose **Embed Selection In…**
    """

    static let insideNote = """
    ### Inside Corner Detector

    **Picture In** and **Reach** are *Passthrough* nodes. They do nothing but hand a value on. That gives each published port one tidy place to arrive, even when several nodes need it.

    Topic 4's *Determinant of Hessians* explains the steps.
    """
}
