import Fabric
import simd

/// One light and the four controls that decide how its shadow looks.
@MainActor
enum SoftAndHardShadows: SampleLesson
{
    static let fileName = "04 - Soft and Hard Shadows.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let softness = sample.add(NumberLFONode(context: context), column: 0, row: 0, named: "Hard to Soft")
        sample.set(softness, "inputPeriod", to: Float(6.0))
        let radius = sample.add(NumberRemapNode(context: context), column: 1, row: 0, named: "0–1 to Shadow Radius")
        sample.set(radius, "inputNewMaxNumber", to: Float(12.0))

        let light = sample.add(DirectionalLightNode(context: context, settings: LightShadowSettings(shadowResolution: 2048)), column: 2, row: 0, named: "Sunlight")
        sample.set(light, "inputPosition", to: simd_float3(2.5, 4.0, 2.5))
        sample.set(light, "inputIntensity", to: Float(2.5))
        sample.set(light, "inputShadowStrength", to: Float(0.9))
        sample.set(light, "inputShadowArea", to: Float(6.0))

        let spin = sample.add(NumberIntegralNode(context: context), column: 0, row: 1, named: "Degrees per Second")
        sample.set(spin, "inputNumber", to: Float(30.0))
        let turn = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 1, row: 1, named: "Turn")
        sample.set(turn, "inputZ", to: Float(25.0))

        let ringShape = sample.addRing(radius: 0.5, tubeRadius: 0.11, column: 1, row: 2, named: "Ring Shape")
        let ringLook = sample.addPhysicalMaterial(simd_float4(1.0, 0.45, 0.1, 1.0), roughness: 0.4, column: 1, row: 3, named: "Ring Look")
        let ring = sample.addMesh(ringShape, ringLook, column: 2, row: 1, named: "Ring", at: simd_float3(0.0, 0.3, 0.0))

        LightingStage.addBackdrop(sample, color: simd_float4(0.8, 0.8, 0.8, 1.0), column: 1, row: 4)
        LightingStage.addCamera(sample, at: simd_float3(0.0, 2.2, 4.2), column: 1, row: 6)

        sample.connect(softness, "outputValue", to: radius, "inputNumber")
        sample.connect(radius, "outputNumber", to: light, "inputShadowRadius")
        sample.connect(spin, "outputNumber", to: turn, "inputY")
        sample.connect(turn, "outputOrientation", to: ring, "inputOrientation")

        sample.publishControl(light, "inputShadowStrength", as: "Shadow Strength")
        sample.publishControl(light, "inputShadowArea", as: "Shadow Area")
        sample.publishControl(light, "inputShadowBias", as: "Shadow Bias")
        sample.publishControl(radius, "inputNewMaxNumber", as: "Softest Shadow Radius")
        sample.publishControl(light, "inputPosition", as: "Sun Position")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Soft and Hard Shadows

    The sun on a clear day makes crisp shadows. A cloudy sky makes fuzzy ones. Here one light slides between the two.

    ### A shadow is a picture

    The light takes a photo from *its own* point of view. Anything it can't see is in shadow. All the settings make sense once you know that.

    - **Shadow Radius** blurs the edge. 0 is a sharp cut-out.
    - **Shadow Strength** is how dark it gets. 0 turns shadows off.
    - **Shadow Area** (Directional only) is how much of the world fits in the photo. **Smaller is sharper**, but anything outside it casts no shadow. Make it just big enough for your scene.
    - **Shadow Bias** is a tiny gap that stops surfaces from shadowing *themselves*. Too low and you get stripes. Too high and the shadow drifts away from its object.

    ### More detail

    Double-click **Sunlight** to choose the **Shadow Resolution**: how many pixels the photo has. This one uses 2048.

    ### No shadow at all?

    Check **Enable Shadows** on the Mesh. The surface that *catches* the shadow needs a **Physical** or **Diffuse** material.
    """

    static let tryThis = """
    ### Try this

    1. Set **Shadow Area** to **50**. The shadow goes blocky: the same pixels cover far more ground.
    2. Set **Shadow Area** to **1**. Now it's cut off.
    3. Set **Shadow Bias** to **0**, then to **0.1**.
    4. Lower **Sun Position**'s *Y* for a long evening shadow.
    5. Switch off *Enable Shadows* on **Ring**. It seems to float: shadows tell us where things *are*.
    """
}
