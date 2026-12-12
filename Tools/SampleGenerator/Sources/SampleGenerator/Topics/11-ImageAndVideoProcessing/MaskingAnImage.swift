import Fabric
import simd

/// A soft circle that slides around, letting part of a picture through.
@MainActor
enum MaskingAnImage: SampleLesson
{
    static let fileName = "04 - Masking an Image.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let picture = sample.addImageEffect("Effects/Generator/Voronoi Cells Noise.metal", column: 3, row: 0, named: "Picture")
        sample.set(picture, "Width", to: 1080)
        sample.set(picture, "Height", to: 1080)
        sample.set(picture, "Color", to: true)
        sample.set(picture, "Cellular Jitter", to: Float(1.0))
        sample.set(picture, "Coordinate Transform", to: BlendingTwoImages.scaling(by: 6.0))

        // The mask: a distance field, filled white inside and black outside, with a soft edge
        let time = sample.add(CurrentTimeNode(context: context), column: 0, row: 1, named: "Clock")
        let spot = sample.addMathExpression("vec2(0.22 * cos(seconds), 0.2 * sin(seconds * 1.7) - 0.25)", column: 1, row: 1, named: "Wandering Spot")

        let circle = sample.addImageEffect("Effects/ShapeGenerator/Circle.metal", column: 2, row: 1, named: "Circle")
        sample.set(circle, "Width", to: 1080)
        sample.set(circle, "Height", to: 1080)
        sample.set(circle, "Resolution", to: simd_float2(1080.0, 1080.0))
        sample.set(circle, "Scale", to: Float(0.8))

        let fill = sample.addImageEffect("Effects/ShapeOperator/SDF Render.metal", column: 3, row: 1, named: "White Inside")
        sample.set(fill, "Fill Color", to: simd_float4(1.0, 1.0, 1.0, 1.0))
        sample.set(fill, "Background Color", to: simd_float4(0.0, 0.0, 0.0, 1.0))

        let softEdge = sample.addRegisteredNode(listedAs: "Gaussian Blur", column: 4, row: 1, named: "Soft Edge")
        sample.set(softEdge, "Amount", to: Float(12.0))

        let mask = sample.addImageEffect("EffectsTwoChannel/Mask/ApplyMask.metal", column: 5, row: 0, named: "Mask")
        let screen = CameraAndImageProcessing.addScreen(sample, column: 6, row: 0)

        sample.connect(time, "outputNumber", to: spot, "seconds")
        sample.connect(spot, "result", to: circle, "Position")
        sample.connect(circle, "outputImage0", to: fill, "Image")
        sample.connect(fill, "outputImage0", to: softEdge, "Image")
        sample.connect(time, "outputNumber", to: picture, "Time")
        sample.connect(picture, "outputImage0", to: mask, "Image")
        sample.connect(softEdge, "outputImage0", to: mask, "Image 2")
        sample.connect(mask, "outputImage0", to: screen, "inputImage")

        sample.publishControl(circle, "Scale", as: "Circle Size")
        sample.publishControl(softEdge, "Amount", as: "Softness")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Masking an Image

    A **mask** is a black and white picture that says which parts of *another* picture to keep. White keeps, black hides, grey is see-through.

    ### Top row: the picture

    Any image will do. This one is colorful *noise*, drawn fresh every frame.

    ### Bottom row: making the mask

    1. **Wandering Spot** works out how far to slide the circle. The shape effects repeat in square tiles, so keep the picture **square** and the slide small, or you'll see a second circle come in from the side.
    2. **Circle** doesn't draw a circle yet. It makes a **distance field**: every pixel holds *how far it is from the circle's edge*.
    3. **White Inside** (*SDF Render*) turns that into white inside and black outside.
    4. **Soft Edge** blurs it, so the picture fades out instead of stopping dead.

    **Mask** (*Apply Mask*) puts the two together.

    ### Why go through a distance field?

    Because you can play with it before it becomes a shape. Join two, cut one out of another, or draw only the outline. They all live in the Sidebar's *Shape Operator* section.
    """

    static let tryThis = """
    ### Try this

    1. Change **Circle Size** and **Softness**.
    2. Add an **Invert** after **Soft Edge**: now the circle is a hole.
    3. Swap **Circle** for **Triangle** or **Cross**.
    4. Wire **Picture** into **Soft Edge** in place of the circle: the noise becomes its own mask.
    5. With a camera as the picture, a **Person Segmentation Mask** makes a mask of *you*.
    """
}
