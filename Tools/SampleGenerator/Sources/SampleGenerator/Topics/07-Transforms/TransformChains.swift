import Fabric
import simd

/// Three orbits from the same recipe: turn, then move out, then (for one) spin.
/// From the older "3b - Transforms". The Getting Started lesson nests orbits;
/// this one is about the order of the steps.
@MainActor
enum TransformChains: SampleLesson
{
    static let fileName = "01 - Transform Chains.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let boxShape = sample.addBox(width: 0.2, height: 0.2, depth: 0.2, column: 6, row: 0, named: "Box Shape")
        let boxLook = sample.addPhysicalMaterial(simd_float4(0.05, 0.25, 1.0, 1.0), roughness: 0.8, column: 6, row: 1, named: "Blue")
        let boxSteps = addOrbit(sample, name: "Box", degreesPerSecond: 50.0, distance: 1.25, geometry: boxShape, material: boxLook, row: 0, spinning: true)

        let ringShape = sample.addRing(radius: 0.12, tubeRadius: 0.04, column: 6, row: 2, named: "Ring Shape")
        let ringLook = sample.addPhysicalMaterial(simd_float4(1.0, 0.1, 0.05, 1.0), roughness: 0.3, metallic: 0.4, column: 6, row: 3, named: "Red")
        addOrbit(sample, name: "Ring", degreesPerSecond: 60.0, distance: 0.75, geometry: ringShape, material: ringLook, row: 2, spinning: false)

        let coneShape = sample.add(ConeGeometryNode(context: context), column: 6, row: 4, named: "Cone Shape")
        sample.set(coneShape, "inputRadius", to: Float(0.07))
        sample.set(coneShape, "inputHeight", to: Float(0.15))
        let coneLook = sample.addPhysicalMaterial(simd_float4(0.95, 0.95, 0.95, 1.0), roughness: 0.8, column: 6, row: 5, named: "White")
        addOrbit(sample, name: "Cone", degreesPerSecond: 100.0, distance: 0.45, geometry: coneShape, material: coneLook, row: 4, spinning: false)

        // The sun glows on its own and must not block the light inside it
        let sunShape = sample.add(IcoSphereGeometryNode(context: context), column: 5, row: 6, named: "Sun Shape")
        sample.set(sunShape, "inputRadius", to: Float(0.25))
        sample.set(sunShape, "inputResolution", to: 3)
        let sunLook = sample.addColorMaterial(simd_float4(1.0, 0.85, 0.2, 1.0), column: 6, row: 6, named: "Sun Color")
        let sun = sample.addMesh(sunShape, sunLook, column: 7, row: 6, named: "Sun")
        sample.set(sun, "inputCastsShadow", to: false)

        let light = sample.add(PointLightNode(context: context), column: 7, row: 7, named: "Sun Light")
        sample.set(light, "inputPosition", to: simd_float3(0.002, 0.0, 0.0))
        sample.set(light, "inputIntensity", to: Float(10.0))
        sample.set(light, "inputRadius", to: Float(1000.0))
        sample.set(light, "inputShadowStrength", to: Float(1.0))
        sample.set(light, "inputShadowBias", to: Float(0.001))

        // The camera looks down at the middle
        let cameraPosition = sample.add(PassThroughNode<simd_float3>(context: context), column: 5, row: 8, named: "Camera Position")
        sample.set(cameraPosition, "input", to: simd_float3(0.0, 3.0, 4.0))
        let cameraAim = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.target), column: 6, row: 8, named: "Look at the Middle")
        sample.set(cameraAim, "inputTarget", to: simd_float3.zero)
        let camera = sample.add(PerspectiveCameraNode(context: context), column: 7, row: 8, named: "Camera")
        sample.connect(cameraPosition, "output", to: cameraAim, "inputPosition")
        sample.connect(cameraPosition, "output", to: camera, "inputPosition")
        sample.connect(cameraAim, "outputOrientation", to: camera, "inputOrientation")

        sample.publishControl(boxSteps.speed, "inputNumber", as: "Box Orbit Speed")
        sample.publishControl(boxSteps.moveOut, "inputTranslation", as: "Box Move Out")
        sample.publishControl(cameraPosition, "input", as: "Camera Position")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    /// A chain of transforms on two rows: turn, move out, and optionally spin in place.
    @discardableResult
    static func addOrbit(_ sample: SampleBuilder, name: String, degreesPerSecond: Float, distance: Float, geometry: Node, material: Node, row: Int, spinning: Bool) -> (speed: Node, moveOut: Node)
    {
        let context = sample.context

        let speed = sample.add(NumberIntegralNode(context: context), column: 0, row: row, named: "\(name) Orbit Speed")
        sample.set(speed, "inputNumber", to: degreesPerSecond)
        let angle = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 1, row: row, named: "\(name) Orbit Angle")
        let turn = sample.add(RotateTransformNode(context: context), column: 2, row: row, named: "1. Turn \(name)")
        let moveOut = sample.add(TranslateTransformNode(context: context), column: 3, row: row, named: "2. Move \(name) Out")
        sample.set(moveOut, "inputTranslation", to: simd_float3(distance, 0.0, 0.0))

        sample.connect(speed, "outputNumber", to: angle, "inputY")
        sample.connect(angle, "outputOrientation", to: turn, "inputRotation")
        sample.connect(turn, "outputTransform", to: moveOut, "inputTransform")

        var lastStep: Node = moveOut

        if spinning
        {
            let spinSpeed = sample.add(NumberIntegralNode(context: context), column: 2, row: row + 1, named: "\(name) Spin Speed")
            sample.set(spinSpeed, "inputNumber", to: Float(80.0))
            let spinAngle = sample.add(ComposeOrientationNode(context: context, strategy: OrientationCompositionMode.euler), column: 3, row: row + 1, named: "\(name) Spin Angle")
            let spin = sample.add(RotateTransformNode(context: context), column: 4, row: row, named: "3. Spin \(name)")

            for axis in ["inputX", "inputY", "inputZ"]
            {
                sample.connect(spinSpeed, "outputNumber", to: spinAngle, axis)
            }
            sample.connect(spinAngle, "outputOrientation", to: spin, "inputRotation")
            sample.connect(moveOut, "outputTransform", to: spin, "inputTransform")
            lastStep = spin
        }

        let result = sample.add(DecomposeTransformNode(context: context, strategy: TransformCompositionMode.trs), column: 5, row: row, named: "\(name) Ends Up")
        let mesh = sample.addMesh(geometry, material, column: 7, row: row, named: name)

        sample.connect(lastStep, "outputTransform", to: result, "inputTransform")
        sample.connect(result, "outputTranslation", to: mesh, "inputPosition")
        sample.connect(result, "outputRotation", to: mesh, "inputOrientation")

        return (speed, moveOut)
    }

    static let introduction = """
    # Transform Chains

    A **transform** is a set of directions: *turn this much, go that far*. Chain a few and you get movement that would be a headache to work out by hand.

    ### Every orbit is the same recipe

    Read each lane left to right:

    1. **Turn** around the middle.
    2. **Move Out** by some distance, *in the direction you're now facing*.
    3. **Ends Up** (*Transform Decompose*) reads off the final position and rotation for the Mesh.

    As the turn grows, "forward" swings around, so moving out traces a circle.

    ### Order matters

    Stand up and try it. *Turn left, then take five steps* puts you somewhere else than *take five steps, then turn left*.

    - Turn, then move: you **orbit**.
    - Move, then turn: you **spin on the spot**.

    The blue box does both. It turns, moves out, then turns again as **3. Spin Box**, so it tumbles as it circles.

    ### Sun Light

    A *Point Light* sits at the middle and shines every way at once. The sun ball has *Enable Shadows* off. Otherwise it would trap its own light.
    """

    static let tryThis = """
    ### Try this

    1. Set **Box Move Out**'s X to **0**. Only the spin is left.
    2. Give **Box Move Out** some height: *(1.25, 0.5, 0)*. It orbits higher up.
    3. Swap the order for the ring: wire **2. Move Ring Out** first and **1. Turn Ring** second. It stops orbiting.
    4. Wire **2. Move Box Out** into **1. Turn Cone**'s *Transform*. Now the cone circles the box: that's a moon.
    """
}
