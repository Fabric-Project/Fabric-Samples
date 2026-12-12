import Fabric
import simd

/// A surface written as three formulas, with one extra variable as a knob.
/// From the older "2b - Custom Parametric Geometry".
@MainActor
enum CustomParametricGeometry: SampleLesson
{
    static let fileName = "02 - Custom Parametric Geometry.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let turning = sample.add(NumberIntegralNode(context: context), column: 0, row: 0, named: "Degrees Turned")
        sample.set(turning, "inputNumber", to: Float(20.0))

        let turn = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 1, row: 0, named: "Turn")

        let formulas = ParametricExpressionSettings(expressionX: "cos(u) * cos(v) * w", expressionY: "sin(u) * sin(v)", expressionZ: "cos(v)")
        let surface = sample.add(MathExpressionParametricGeometryNode(context: context, settings: formulas), column: 1, row: 1, named: "Formula Surface")
        sample.set(surface, "w", to: Float(2.0))

        let look = sample.addPhysicalMaterial(simd_float4(0.9, 0.75, 0.5, 1.0), roughness: 0.35, metallic: 0.3, column: 1, row: 2, named: "Look")

        let mesh = sample.addMesh(surface, look, column: 2, row: 0, named: "Surface")
        sample.set(mesh, "inputScale", to: simd_float3(repeating: 0.35))
        sample.set(mesh, "inputDoubleSided", to: true)
        sample.set(mesh, "inputCullingMode", to: "None")

        let light = sample.add(DirectionalLightNode(context: context), column: 2, row: 1, named: "Light")
        sample.set(light, "inputPosition", to: simd_float3(1.0, 2.0, 5.0))
        sample.set(light, "inputIntensity", to: Float(2.0))

        // The surface has two sides, and one light only ever reaches one of them
        let backLight = sample.add(DirectionalLightNode(context: context), column: 2, row: 2, named: "Back Light")
        sample.set(backLight, "inputPosition", to: simd_float3(-1.0, -2.0, -5.0))
        sample.set(backLight, "inputColor", to: simd_float3(0.45, 0.6, 1.0))
        sample.set(backLight, "inputIntensity", to: Float(2.0))

        for eitherLight in [light, backLight]
        {
            sample.set(eitherLight, "inputShadowStrength", to: Float(0.0))
        }

        sample.connect(turning, "outputNumber", to: turn, "inputX")
        sample.connect(turning, "outputNumber", to: turn, "inputY")
        sample.connect(turn, "outputOrientation", to: mesh, "inputOrientation")

        sample.publishControl(surface, "w", as: "Stretch (w)")
        sample.publishControl(turning, "inputNumber", as: "Turn Speed")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Custom Parametric Geometry

    Fabric has plenty of ready-made shapes. **Parametric Expression Geometry** lets you write your own.

    ### A sheet, bent by math

    Picture a flat rubber sheet. Every spot on it has two coordinates, **u** (across) and **v** (up). Three formulas say where each spot ends up in space:

    - **X** = `cos(u) * cos(v) * w`
    - **Y** = `sin(u) * sin(v)`
    - **Z** = `cos(v)`

    Change a formula and the sheet bends another way. Double-click **Formula Surface** to edit them.

    ### Your own knobs

    `u` and `v` are filled in for you. Any *other* name you use becomes an input on the node. We used `w`, so there's a **w** port: wire anything into it.

    ### Turning

    **Degrees Turned** is a *Number Integral*: it adds up its input over time, so an input of 20 turns the shape 20 degrees every second.
    """

    static let tryThis = """
    ### Try this

    1. Slide **Stretch (w)** from **0** to **3** in the Inspector.
    2. Wire an **LFO** into **Formula Surface**'s *w* to make it breathe.
    3. Make a ball: X `cos(u) * sin(v)`, Y `sin(u) * sin(v)`, Z `cos(v)`.
    4. Make a wavy sheet: X `u / 3`, Y `v / 3`, Z `sin(u * 3) * cos(v * 3) * w`.
    5. Set **Formula Surface**'s *Primitive* to **Line** to see how it's built.
    """
}
