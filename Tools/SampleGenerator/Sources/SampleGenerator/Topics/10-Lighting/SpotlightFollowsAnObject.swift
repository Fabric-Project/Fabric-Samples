import Fabric
import simd

/// Two stage spotlights that track a moving performer.
@MainActor
enum SpotlightFollowsAnObject: SampleLesson
{
    static let fileName = "03 - Spotlight Follows an Object.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let clock = sample.add(NumberIntegralNode(context: context), column: 0, row: 0, named: "Performer Speed")
        sample.set(clock, "inputNumber", to: Float(0.8))
        let spot = sample.addMathExpression("""
        out performer = vec3(sin(time) * 1.5, abs(sin(time * 4)) * 0.4 - 0.25, sin(time * 2) * 0.6);
        out late = vec3(sin(time - delay) * 1.5, 0, sin((time - delay) * 2) * 0.6)
        """, column: 1, row: 0, named: "Performer, and a Moment Ago")
        sample.set(spot, "delay", to: Float(0.35))

        let quick = LightingStage.addSpotLight(sample, color: simd_float3(1.0, 0.75, 0.4), intensity: 80.0, at: simd_float3(-2.5, 3.2, 2.0), innerAngle: 7.0, outerAngle: 10.0, column: 2, row: 0, named: "Quick Spotlight")
        let slow = LightingStage.addSpotLight(sample, color: simd_float3(0.35, 0.6, 1.0), intensity: 80.0, at: simd_float3(2.5, 3.2, 2.0), innerAngle: 7.0, outerAngle: 10.0, column: 2, row: 1, named: "Slow Spotlight")
        let house = LightingStage.addPointLight(sample, color: simd_float3(0.5, 0.5, 0.7), intensity: 0.8, at: simd_float3(0.0, 3.0, 3.0), shadows: 0.0, column: 2, row: 2, named: "House Light")

        let ballShape = sample.addSphere(radius: 0.25, column: 3, row: 0, named: "Performer Shape")
        let ballLook = sample.addPhysicalMaterial(simd_float4(0.95, 0.95, 0.95, 1.0), roughness: 0.35, column: 3, row: 1, named: "Performer Look")
        let performer = sample.addMesh(ballShape, ballLook, column: 4, row: 0, named: "Performer")
        LightingStage.addBackdrop(sample, column: 3, row: 2)
        LightingStage.addCamera(sample, column: 3, row: 4)

        sample.connect(clock, "outputNumber", to: spot, "time")
        sample.connect(spot, "performer", to: performer, "inputPosition")
        sample.connect(spot, "performer", to: quick, "inputLookAt")
        sample.connect(spot, "late", to: slow, "inputLookAt")

        sample.publishControl(spot, "delay", as: "Slow Spotlight's Delay")
        sample.publishControl(quick, "inputAngleOuter", as: "Quick Spotlight's Width")
        sample.publishControl(house, "inputIntensity", as: "House Light")
        sample.publishControl(clock, "inputNumber", as: "Performer Speed")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Spotlight Follows an Object

    Every light has a **Look At** input. Wire in a moving position and the light tracks it. No *Orientation Compose* needed: the light does the aiming by itself.

    ### Two operators

    - The **orange** light gets the performer's exact position, bounces and all. It never misses.
    - The **blue** light gets the position from **a moment ago**, and ignores the bouncing. It feels like a person is steering it, always slightly behind.

    Where both hit, the colors add up to nearly white. See the two shadows? Each is only dark in *one* color: the other light fills it in.

    ### Keep a little light on

    **House Light** is a dim Point Light with no shadows. Without it, everything outside the beams would be pure black.
    """

    static let tryThis = """
    ### Try this

    1. Set **Slow Spotlight's Delay** to **0**, then to **1**.
    2. Turn **House Light** off.
    3. Swap them round: keep *Look At* still and move the light's **Position**. That's a swinging lamp.
    4. Wire the **Cursor** into *Look At* and operate the light yourself.
    5. Give the colors an **LFO** each for a rock concert.
    """
}
