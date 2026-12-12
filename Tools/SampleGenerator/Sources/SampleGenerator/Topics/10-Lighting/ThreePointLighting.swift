import Fabric
import simd

/// The classic portrait setup: key, fill and rim, each with its own dimmer.
@MainActor
enum ThreePointLighting: SampleLesson
{
    static let fileName = "02 - Three Point Lighting.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let key = LightingStage.addSpotLight(sample, color: simd_float3(1.0, 0.88, 0.72), intensity: 70.0, at: simd_float3(-2.5, 2.5, 3.5), innerAngle: 18.0, outerAngle: 32.0, column: 0, row: 0, named: "Key Light")
        let fill = LightingStage.addPointLight(sample, color: simd_float3(0.45, 0.6, 1.0), intensity: 5.0, at: simd_float3(3.0, 0.6, 3.0), shadows: 0.0, column: 0, row: 1, named: "Fill Light")
        let rim = LightingStage.addSpotLight(sample, color: simd_float3(1.0, 1.0, 1.0), intensity: 120.0, at: simd_float3(1.6, 2.6, -2.2), innerAngle: 18.0, outerAngle: 32.0, column: 0, row: 2, named: "Rim Light")

        // A simple bust: a head on shoulders
        let look = sample.addPhysicalMaterial(simd_float4(0.75, 0.7, 0.68, 1.0), roughness: 0.45, column: 1, row: 3, named: "Clay")
        let headShape = sample.addSphere(radius: 0.42, column: 1, row: 0, named: "Head Shape")
        sample.addMesh(headShape, look, column: 2, row: 0, named: "Head", at: simd_float3(0.0, 0.45, 0.0))
        let noseShape = sample.addSphere(radius: 0.1, column: 1, row: 1, named: "Nose Shape")
        sample.addMesh(noseShape, look, column: 2, row: 1, named: "Nose", at: simd_float3(0.0, 0.42, 0.44))
        let shouldersShape = sample.addSphere(radius: 0.5, column: 1, row: 2, named: "Shoulders Shape")
        let shoulders = sample.addMesh(shouldersShape, look, column: 2, row: 2, named: "Shoulders", at: simd_float3(0.0, -0.45, 0.0))
        sample.set(shoulders, "inputScale", to: simd_float3(1.35, 1.0, 0.75))

        LightingStage.addBackdrop(sample, color: simd_float4(0.16, 0.17, 0.2, 1.0), column: 1, row: 4)
        LightingStage.addCamera(sample, at: simd_float3(0.0, 0.5, 4.4), column: 1, row: 6)

        sample.publishControl(key, "inputIntensity", as: "Key Brightness")
        sample.publishControl(fill, "inputIntensity", as: "Fill Brightness")
        sample.publishControl(rim, "inputIntensity", as: "Rim Brightness")
        sample.publishControl(key, "inputPosition", as: "Key Position")
        sample.publishControl(key, "inputColor", as: "Key Color")
        sample.publishControl(fill, "inputColor", as: "Fill Color")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Three Point Lighting

    Photographers and filmmakers have lit people this way for a hundred years. Three lights, three jobs.

    ### Key: the main one

    The brightest, off to one side and above. It decides the **shape** and the mood. Here it's warm, from the left.

    ### Fill: the helper

    Softens the dark side, so you can still see into the shadows. It's much dimmer, and casts **no shadow of its own**: two sets of shadows look messy. Here it's cool and blue, from the right. Warm against cool makes a picture feel deep.

    ### Rim: the outline

    Shines from **behind**, and draws a bright edge that lifts the subject off the background.
    """

    static let tryThis = """
    ### Try this

    1. Turn all three *Brightness* controls to **0**, then bring them up one at a time: key, fill, rim.
    2. **Drama:** Fill **0**. Half the face is lost in the dark.
    3. **Friendly:** raise the Fill until the shadows almost vanish.
    4. **Campfire:** move the Key *below* the face: `0, -0.4, 3`
    5. **Silhouette:** only the Rim.
    """
}
