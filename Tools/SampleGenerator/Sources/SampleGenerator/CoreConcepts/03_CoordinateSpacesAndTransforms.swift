import Fabric
import simd

/// Lesson 03: screen space and world space, degrees and radians, and nested
/// parents and children: the mouse turns a solar system, a planet orbits inside
/// it, and a moon orbits the planet. A point light inside the sun casts the
/// shadows that make the nesting readable.
@MainActor
enum CoordinateSpacesAndTransforms
{
    static let fileName = "03_Coordinate_Spaces_And_Transforms.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        // Screen space: the mouse
        let cursor = sample.add(CursorNode(context: context), column: 0, row: 0, named: "Mouse")

        let mouseApart = sample.add(DecomposeVectorNode(context: context, strategy: VectorType.float2), column: 1, row: 0, named: "Mouse X and Y")

        let turnFromMouseX = sample.add(NumberRemapNode(context: context), column: 2, row: 0, named: "Mouse X to Turn")
        sample.set(turnFromMouseX, "inputMinNumber", to: Float(-1.0))
        sample.set(turnFromMouseX, "inputMaxNumber", to: Float(1.0))
        sample.set(turnFromMouseX, "inputNewMinNumber", to: Float(-180.0))
        sample.set(turnFromMouseX, "inputNewMaxNumber", to: Float(180.0))

        let tiltFromMouseY = sample.add(NumberRemapNode(context: context), column: 2, row: 1, named: "Mouse Y to Tilt")
        sample.set(tiltFromMouseY, "inputMinNumber", to: Float(-0.5))
        sample.set(tiltFromMouseY, "inputMaxNumber", to: Float(0.5))
        sample.set(tiltFromMouseY, "inputNewMinNumber", to: Float(70.0))
        sample.set(tiltFromMouseY, "inputNewMaxNumber", to: Float(-10.0))

        let pivotTurn = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 3, row: 0, named: "Pivot Turn")

        // Knobs from outside, carried in through published ports
        let orbitOffset = sample.add(PassThroughNode<simd_float3>(context: context), column: 3, row: 1, named: "Orbit Offset")
        sample.set(orbitOffset, "input", to: simd_float3(0.9, 0.0, 0.0))

        let orbitSpeed = sample.add(PassThroughNode<Float>(context: context), column: 3, row: 2, named: "Orbit Speed")
        sample.set(orbitSpeed, "input", to: Float(30.0))

        let spinSpeed = sample.add(PassThroughNode<Float>(context: context), column: 3, row: 3, named: "Spin Speed")
        sample.set(spinSpeed, "input", to: Float(90.0))

        // A box of nodes; it shows only the ports published from inside it
        let solarSystem = sample.add(SubgraphNode(context: context), column: 4, row: 0, named: "Solar System")
        let inlets = buildInsideOfSolarSystem(sample, solarSystem: solarSystem)

        // The sun's light, right in the middle where the sun is. It casts shadows.
        let sunLight = sample.add(PointLightNode(context: context), column: 4, row: 1, named: "Sun Light")
        sample.set(sunLight, "inputPosition", to: simd_float3(0.0, 0.0, 0.002))
        sample.set(sunLight, "inputIntensity", to: Float(10.0))
        sample.set(sunLight, "inputRadius", to: Float(1000.0))
        sample.set(sunLight, "inputShadowStrength", to: Float(1.0))
        sample.set(sunLight, "inputShadowRadius", to: Float(4.0))
        sample.set(sunLight, "inputShadowBias", to: Float(0.001))

        sample.connect(cursor.outputCursorPositionInFabricUnits, to: sample.port(mouseApart, "inputVector"))
        sample.connect(mouseApart, "outputComponent0", to: turnFromMouseX, "inputNumber")
        sample.connect(mouseApart, "outputComponent1", to: tiltFromMouseY, "inputNumber")
        sample.connect(turnFromMouseX, "outputNumber", to: pivotTurn, "inputY")
        sample.connect(tiltFromMouseY, "outputNumber", to: pivotTurn, "inputX")
        sample.connect(sample.port(pivotTurn, "outputOrientation"), to: inlets.turn)
        sample.connect(sample.port(orbitOffset, "output"), to: inlets.orbitOffset)
        sample.connect(sample.port(orbitSpeed, "output"), to: inlets.orbitSpeed)
        sample.connect(sample.port(spinSpeed, "output"), to: inlets.spinSpeed)

        sample.publishControl(orbitOffset, "input", as: "Orbit Offset")
        sample.publishControl(orbitSpeed, "input", as: "Orbit Speed")
        sample.publishControl(spinSpeed, "input", as: "Spin Speed")
        sample.publishControl(sunLight, "inputShadowStrength", as: "Shadow Strength")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    /// The four ports the Solar System shows outside.
    struct SolarSystemInlets
    {
        let turn: Fabric.Port
        let orbitOffset: Fabric.Port
        let orbitSpeed: Fabric.Port
        let spinSpeed: Fabric.Port
    }

    /// Two chains of transforms. The planet's: the whole system's turn, then
    /// the orbit, then the move out, then its own spin. The moon's branches off
    /// after the planet's move out, so it orbits the planet wherever it goes.
    static func buildInsideOfSolarSystem(_ sample: SampleBuilder, solarSystem: SubgraphNode) -> SolarSystemInlets
    {
        let context = sample.context

        // Rows 1–3: angles that grow with time
        let time = sample.add(CurrentTimeNode(context: context), column: 0, row: 1, inside: solarSystem)

        let timesOrbitSpeed = addTimesNode(sample, named: "× Orbit Speed", by: 30.0, column: 1, row: 1, inside: solarSystem)
        let orbitAngle = addYTurn(sample, named: "Orbit Angle", column: 2, row: 1, inside: solarSystem)

        let timesSpinSpeed = addTimesNode(sample, named: "× Spin Speed", by: 90.0, column: 1, row: 2, inside: solarSystem)
        let spinAngle = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 2, row: 2, named: "Spin Angle", inside: solarSystem)

        let timesMoonSpeed = addTimesNode(sample, named: "× Moon Speed", by: 150.0, column: 1, row: 3, inside: solarSystem)
        let moonAngle = addYTurn(sample, named: "Moon Angle", column: 2, row: 3, inside: solarSystem)

        // Row 0: the planet's chain, parent first, then children
        let parentTurn = sample.add(RotateTransformNode(context: context), column: 3, row: 0, named: "Parent: Turn", inside: solarSystem)
        let orbit = sample.add(RotateTransformNode(context: context), column: 4, row: 0, named: "Orbit", inside: solarSystem)

        let moveOut = sample.add(TranslateTransformNode(context: context), column: 5, row: 0, named: "Move Out", inside: solarSystem)
        sample.set(moveOut, "inputTranslation", to: simd_float3(0.9, 0.0, 0.0))

        let ownSpin = sample.add(RotateTransformNode(context: context), column: 6, row: 0, named: "Own Spin", inside: solarSystem)
        let planetPlacement = sample.add(DecomposeTransformNode(context: context, strategy: TransformCompositionMode.trs), column: 8, row: 0, named: "Planet Ends Up", inside: solarSystem)
        let planet = sample.add(MeshNode(context: context), column: 9, row: 0, named: "Planet", inside: solarSystem)

        let planetGeometry = sample.add(BoxGeometryNode(context: context), column: 8, row: 1, inside: solarSystem)
        sample.set(planetGeometry, "inputWidthParam", to: Float(0.25))
        sample.set(planetGeometry, "inputHeightParam", to: Float(0.25))
        sample.set(planetGeometry, "inputDepthParam", to: Float(0.25))

        let planetLook = sample.add(StandardMaterialNode(context: context), column: 8, row: 2, named: "Planet Look", inside: solarSystem)
        sample.set(planetLook, "inputBaseColor", to: simd_float4(0.2, 0.45, 1.0, 1.0))
        sample.set(planetLook, "inputRoughness", to: Float(0.6))

        // Row 3: the moon's chain branches off after the planet moves out
        let moonOrbit = sample.add(RotateTransformNode(context: context), column: 6, row: 3, named: "Moon Orbit", inside: solarSystem)

        let moonMoveOut = sample.add(TranslateTransformNode(context: context), column: 7, row: 3, named: "Moon Move Out", inside: solarSystem)
        sample.set(moonMoveOut, "inputTranslation", to: simd_float3(0.32, 0.0, 0.0))

        let moonPlacement = sample.add(DecomposeTransformNode(context: context, strategy: TransformCompositionMode.trs), column: 8, row: 3, named: "Moon Ends Up", inside: solarSystem)
        let moon = sample.add(MeshNode(context: context), column: 9, row: 3, named: "Moon", inside: solarSystem)

        let moonGeometry = sample.add(SphereGeometryNode(context: context), column: 8, row: 4, inside: solarSystem)
        sample.set(moonGeometry, "inputRadius", to: Float(0.07))

        let moonLook = sample.add(StandardMaterialNode(context: context), column: 8, row: 5, named: "Moon Look", inside: solarSystem)
        sample.set(moonLook, "inputBaseColor", to: simd_float4(0.85, 0.85, 0.8, 1.0))
        sample.set(moonLook, "inputRoughness", to: Float(0.9))

        // Row 6: the sun. It glows on its own and must not block its own light.
        let sunGeometry = sample.add(IcoSphereGeometryNode(context: context), column: 7, row: 6, inside: solarSystem)
        sample.set(sunGeometry, "inputRadius", to: Float(0.22))
        sample.set(sunGeometry, "inputResolution", to: 3)

        let sunLook = sample.add(BasicColorMaterialNode(context: context), column: 8, row: 6, named: "Sun Look", inside: solarSystem)
        sample.set(sunLook, "inputColor", to: simd_float4(1.0, 0.85, 0.3, 1.0))

        let sun = sample.add(MeshNode(context: context), column: 9, row: 6, named: "Sun", inside: solarSystem)
        sample.set(sun, "inputCastsShadow", to: false)

        // Time into angles
        sample.connect(time, "outputNumber", to: timesOrbitSpeed, "inputNumber1")
        sample.connect(time, "outputNumber", to: timesSpinSpeed, "inputNumber1")
        sample.connect(time, "outputNumber", to: timesMoonSpeed, "inputNumber1")
        sample.connect(timesOrbitSpeed, "outputNumber", to: orbitAngle, "inputY")
        sample.connect(timesSpinSpeed, "outputNumber", to: spinAngle, "inputX")
        sample.connect(timesSpinSpeed, "outputNumber", to: spinAngle, "inputY")
        sample.connect(timesMoonSpeed, "outputNumber", to: moonAngle, "inputY")

        // The planet's chain
        sample.connect(parentTurn, "outputTransform", to: orbit, "inputTransform")
        sample.connect(orbitAngle, "outputOrientation", to: orbit, "inputRotation")
        sample.connect(orbit, "outputTransform", to: moveOut, "inputTransform")
        sample.connect(moveOut, "outputTransform", to: ownSpin, "inputTransform")
        sample.connect(spinAngle, "outputOrientation", to: ownSpin, "inputRotation")
        sample.connect(ownSpin, "outputTransform", to: planetPlacement, "inputTransform")
        sample.connect(planetPlacement, "outputTranslation", to: planet, "inputPosition")
        sample.connect(planetPlacement, "outputRotation", to: planet, "inputOrientation")
        sample.connect(planetGeometry, "outputGeometry", to: planet, "inputGeometry")
        sample.connect(planetLook, "outputMaterial", to: planet, "inputMaterial")

        // The moon's chain starts where the planet is, before the planet's own spin
        sample.connect(moveOut, "outputTransform", to: moonOrbit, "inputTransform")
        sample.connect(moonAngle, "outputOrientation", to: moonOrbit, "inputRotation")
        sample.connect(moonOrbit, "outputTransform", to: moonMoveOut, "inputTransform")
        sample.connect(moonMoveOut, "outputTransform", to: moonPlacement, "inputTransform")
        sample.connect(moonPlacement, "outputTranslation", to: moon, "inputPosition")
        sample.connect(moonGeometry, "outputGeometry", to: moon, "inputGeometry")
        sample.connect(moonLook, "outputMaterial", to: moon, "inputMaterial")

        sample.connect(sunGeometry, "outputGeometry", to: sun, "inputGeometry")
        sample.connect(sunLook, "outputMaterial", to: sun, "inputMaterial")

        sample.note(insideNote, .left, inside: solarSystem)

        return SolarSystemInlets(turn: sample.publish(parentTurn, "inputRotation", as: "Turn", from: solarSystem),
                                 orbitOffset: sample.publish(moveOut, "inputTranslation", as: "Orbit Offset", from: solarSystem),
                                 orbitSpeed: sample.publish(timesOrbitSpeed, "inputNumber2", as: "Orbit Speed", from: solarSystem),
                                 spinSpeed: sample.publish(timesSpinSpeed, "inputNumber2", as: "Spin Speed", from: solarSystem))
    }

    static func addTimesNode(_ sample: SampleBuilder, named friendlyName: String, by factor: Float, column: Int, row: Int, inside subgraph: SubgraphNode) -> NumberBinaryOperator
    {
        let times = sample.add(NumberBinaryOperator(context: sample.context), column: column, row: row, named: friendlyName, inside: subgraph)
        sample.set(times, "inputParam", to: "Multiply")
        sample.set(times, "inputNumber2", to: factor)
        return times
    }

    static func addYTurn(_ sample: SampleBuilder, named friendlyName: String, column: Int, row: Int, inside subgraph: SubgraphNode) -> ComposeOrientationNode
    {
        sample.add(ComposeOrientationNode(context: sample.context, strategy: OrientationCompositionMode.euler), column: column, row: row, named: friendlyName, inside: subgraph)
    }

    static let introduction = """
    # 03 · Space, Positions and Parents

    ### Where is (0, 0, 0)?

    Right in the middle of the screen.

    - **X** goes right (negative X goes left).
    - **Y** goes up.
    - **Z** comes toward you, out of the screen.

    In this starting view the screen is **2 units tall**: Y = 1 at the top, Y = -1 at the bottom.

    ### Two kinds of space

    - **Screen space** is where your mouse is on the window. The **Mouse** node (a *Cursor*) gives it two ways: *Pixels* (counting the dots on your display) and *Units*, which run from -1 at the left edge to 1 at the right edge.
    - **World space** is where things live in 3D.

    The two don't line up on their own, and that's fine: here we never place anything *at* the mouse. We turn "how far across the window" into "how far to turn", using the **Remap** nodes. Lesson 04 is all about Remap.

    ### Degrees and radians

    Fabric's rotation nodes, like **Orientation Compose**, use **degrees**: 360 is one full turn.

    Some math nodes, like *Number Function*'s Sine, use **radians**: one full turn is about **6.28** (2 × π).

    If something spins far too fast or barely moves, check which one a node expects!

    ### A box with plugs

    **Solar System** is a *Sub Graph*: a node with a little graph inside. Double-click it to step in.

    From outside it shows four inputs: **Turn**, **Orbit Offset**, **Orbit Speed** and **Spin Speed**. Those are **published ports**: ports inside that were chosen to show on the outside. A Sub Graph shows only what's published. Lesson 10 shows how to make your own.

    The mouse builds a turn and plugs it into **Turn**. The knobs are published once more at the top level, so they sit in the Inspector's **Published** section.

    ### Light and shadow

    **Sun Light** is a *Point Light*: it shines in every direction from one spot, like a bulb. It sits right in the middle of the sun, and it casts **shadows**. Watch the moon slip into the planet's shadow, and the planet darken the moon.

    The sun itself has *Enable Shadows* switched off, or it would block its own light.
    """

    static let tryThis = """
    ### Try this

    1. Move the mouse left and right over the output window to turn the whole system, and up and down to tilt it so you look from above.
    2. In the Inspector, set **Orbit Offset**'s X to **0**: the planet sits inside the sun, and only the moon still circles. Try **1.3** for a wider orbit.
    3. Set **Orbit Speed** to **0** to stop the planet in place. The moon keeps circling it.
    4. Set **Shadow Strength** to **0**, then back to **1**. Shadows are a big part of what makes 3D read as 3D.
    5. Double-click **Solar System** to step inside. Order matters: wire **Moon Orbit** from **Own Spin** instead of **Move Out**. Now the moon is carried by the planet's tumble too!
    """

    static let insideNote = """
    ### Inside Solar System: parents and children

    The planet's place is worked out as a **chain**, read left to right along the top row:

    1. **Parent: Turn** takes the turn from outside (through the published *Turn* port).
    2. **Orbit** turns around the middle, a little more every second.
    3. **Move Out** moves to the side by the *Orbit Offset* from outside, *in the turned direction*.
    4. **Own Spin** tumbles the planet around its own middle.
    5. **Planet Ends Up** splits the result into a position and a rotation for the Planet.

    Each step works *on top of* the one before it. That's what parent and child mean: the child moves relative to its parent, so when the parent turns, the child is carried around with it, like a seat on a merry-go-round.

    ### A child can be a parent too

    The **moon's** chain (lower row) starts from **Move Out**, right where the planet is. So the moon circles the *planet*, wherever the planet goes: mouse → system → planet → moon, four levels deep.

    It branches off *before* **Own Spin**, so the planet's tumble doesn't fling the moon around.

    ### Turning with time

    **Graph Time** counts seconds. Each **×** node multiplies them by a speed in degrees per second, and an **Orientation Compose** turns that into a rotation.
    """
}
