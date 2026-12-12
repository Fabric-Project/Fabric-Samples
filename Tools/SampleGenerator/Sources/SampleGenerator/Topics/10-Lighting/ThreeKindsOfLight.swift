import Fabric
import simd

/// The same set lit by a Directional, a Point and a Spot Light, in turn.
@MainActor
enum ThreeKindsOfLight: SampleLesson
{
    static let fileName = "01 - Three Kinds of Light.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let clock = sample.add(CurrentTimeNode(context: context), column: 0, row: 0, named: "Clock")
        let turns = sample.addMathExpression("""
        let turn = floor(mod(seconds / secondsEach, 3));
        out sun = (1 - step(1, turn)) * 2.5;
        out bulb = step(1, turn) * (1 - step(2, turn)) * 8;
        out spot = step(2, turn) * 60
        """, column: 1, row: 0, named: "Take Turns")
        sample.set(turns, "secondsEach", to: Float(3.0))

        let sun = sample.add(DirectionalLightNode(context: context, settings: LightShadowSettings(shadowResolution: 2048)), column: 2, row: 0, named: "1. Directional (Sun)")
        sample.set(sun, "inputPosition", to: simd_float3(3.0, 4.0, 4.0))
        sample.set(sun, "inputShadowStrength", to: Float(0.9))
        let bulb = LightingStage.addPointLight(sample, color: simd_float3(1.0, 0.8, 0.5), intensity: 8.0, at: simd_float3(0.55, 0.7, 0.9), shadows: 0.9, column: 2, row: 1, named: "2. Point (Bulb)")
        let spot = LightingStage.addSpotLight(sample, color: simd_float3(0.7, 0.85, 1.0), intensity: 60.0, at: simd_float3(-2.0, 3.0, 3.0), innerAngle: 10.0, outerAngle: 16.0, column: 2, row: 2, named: "3. Spot (Torch)")

        LightingStage.addThreeShapes(sample, column: 3, row: 0)
        LightingStage.addBackdrop(sample, column: 3, row: 4)
        LightingStage.addCamera(sample, column: 3, row: 6)

        sample.connect(clock, "outputNumber", to: turns, "seconds")
        sample.connect(turns, "sun", to: sun, "inputIntensity")
        sample.connect(turns, "bulb", to: bulb, "inputIntensity")
        sample.connect(turns, "spot", to: spot, "inputIntensity")

        sample.publishControl(turns, "secondsEach", as: "Seconds Each")
        sample.publishControl(sun, "inputPosition", as: "Sun Position")
        sample.publishControl(bulb, "inputPosition", as: "Bulb Position")
        sample.publishControl(spot, "inputAngleOuter", as: "Torch Width")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Three Kinds of Light

    One set, three lights, taking turns. Watch the **shadows**: they give away which is which.

    ### 1. Directional: the sun (white)

    So far away that all its light travels the **same way**. Every shadow points in the same direction, and it's equally bright everywhere.

    It shines from *Position* toward *Look At*. Only the direction matters, not the distance.

    ### 2. Point: a bulb (warm)

    Shines in **every direction** from one spot. Shadows fan out *away* from it, and things close by are much brighter.

    *Radius* is how far its light can reach. It starts at **1**, which is tiny! If a Point Light seems broken, raise it first.

    ### 3. Spot: a torch (blue)

    A **cone** of light. *Inner Angle* is fully bright, and it fades out to *Outer Angle*. Set them close together for a crisp edge, and far apart for a soft one.

    ### Which material?

    Lights only show on materials that react to them: **Physical** and **Diffuse**. A **Color Material** ignores lights completely.
    """

    static let tryThis = """
    ### Try this

    1. Move **Bulb Position** around. Put it *behind* the box.
    2. Change **Torch Width** to **40**, then **5**.
    3. Set **Seconds Each** to **0.2**. Disco!
    4. Wire your own numbers into all three *Intensities* and mix them.
    5. Spot Lights need big numbers: their *Intensity* goes up to **300**.
    """
}
