import Fabric
import simd

/// A Spot Light that throws a moving picture over a scene.
/// From the older "3c - Lighting", with a generated picture in place of a movie file.
@MainActor
enum LightAsAProjector: SampleLesson
{
    static let fileName = "05 - Light as a Projector.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let clock = sample.add(CurrentTimeNode(context: context), column: 0, row: 0, named: "Clock")
        let film = sample.addImageEffect("Effects/Generator/Voronoi Cells Noise.metal", column: 1, row: 0, named: "Film")
        sample.set(film, "Width", to: 1024)
        sample.set(film, "Height", to: 1024)
        sample.set(film, "Color", to: true)
        sample.set(film, "Cellular Jitter", to: Float(1.0))
        sample.set(film, "Contrast", to: Float(1.6))
        sample.set(film, "Coordinate Transform", to: BlendingTwoImages.scaling(by: 5.0))

        let projector = LightingStage.addSpotLight(sample, color: simd_float3(1.0, 1.0, 1.0), intensity: 40.0, at: simd_float3(-2.4, 1.6, 4.0), innerAngle: 24.0, outerAngle: 26.0, column: 2, row: 0, named: "Projector")
        sample.set(projector, "inputProjectionMode", to: "Color")
        sample.set(projector, "inputShadowRadius", to: Float(0.0))

        let spin = sample.add(NumberIntegralNode(context: context), column: 0, row: 1, named: "Degrees per Second")
        sample.set(spin, "inputNumber", to: Float(25.0))
        let turn = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 1, row: 1, named: "Turn")
        sample.set(turn, "inputX", to: Float(20.0))
        let boxShape = sample.addBox(width: 0.8, height: 0.8, depth: 0.8, column: 1, row: 2, named: "Box Shape")
        let boxLook = sample.addPhysicalMaterial(simd_float4(0.95, 0.95, 0.95, 1.0), roughness: 0.7, column: 1, row: 3, named: "White")
        let box = sample.addMesh(boxShape, boxLook, column: 2, row: 1, named: "Box", at: simd_float3(0.0, 0.35, 0.0))

        LightingStage.addBackdrop(sample, color: simd_float4(0.9, 0.9, 0.9, 1.0), column: 1, row: 4)
        LightingStage.addCamera(sample, column: 1, row: 6)

        sample.connect(clock, "outputNumber", to: film, "Time")
        sample.connect(film, "outputImage0", to: projector, "inputProjectionImage")
        sample.connect(spin, "outputNumber", to: turn, "inputY")
        sample.connect(turn, "outputOrientation", to: box, "inputOrientation")

        sample.publishControl(projector, "inputProjectionMode", as: "Projection Mode")
        sample.publishControl(projector, "inputIntensity", as: "Projector Brightness")
        sample.publishControl(projector, "inputAngleOuter", as: "Picture Size")
        sample.publishControl(film, "Contrast", as: "Film Contrast")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Light as a Projector

    Put a picture in front of a torch and you have a projector. A **Spot Light** has an input for exactly that: **Projection Image**.

    The picture wraps over everything it hits, and the box throws a real shadow in the beam.

    ### Two modes

    - **Color**: the picture's own colors become the light. A film projector, or a stained glass window.
    - **Mask**: only the picture's *brightness* counts, and the light keeps its own *Color*. A window frame, leaves, venetian blinds. Stage crews call it a **gobo**.

    ### Any image will do

    **Film** is a noise generator, so this sample needs no files. A **Movie Provider**, a **Camera Provider**, or a whole scene from **Render To Image and Depth** works just the same.

    ### Edges

    The Spot Light still has its cone. *Outer Angle* sets how big the picture is, and the round edge cuts it off.
    """

    static let tryThis = """
    ### Try this

    1. Set **Projection Mode** to **Mask**, then change the **Projector**'s *Color*.
    2. Swap **Film** for a **Test Card**. It's a good way to see how the picture lands.
    3. Use a **Movie Provider** and a moving *Position* for a haunted house.
    4. Make light through water: mode *Mask*, a pale blue *Color*, and slow-moving noise with lots of contrast.
    """
}
