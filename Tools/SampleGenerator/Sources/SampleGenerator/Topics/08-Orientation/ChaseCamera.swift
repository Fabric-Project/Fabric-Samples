import Fabric
import simd

/// A camera that follows a ball round a track, a moment behind it.
@MainActor
enum ChaseCamera: SampleLesson
{
    static let fileName = "07 - Chase Camera.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let clock = sample.add(NumberIntegralNode(context: context), column: 0, row: 0, named: "Driving Speed")
        sample.set(clock, "inputNumber", to: Float(0.45))
        let delay = sample.add(PassThroughNode<Float>(context: context), column: 0, row: 1, named: "How Far Behind")
        sample.set(delay, "input", to: Float(0.5))
        let height = sample.add(PassThroughNode<Float>(context: context), column: 0, row: 2, named: "Camera Height")
        sample.set(height, "input", to: Float(0.9))

        let ballSpot = sample.addMathExpression("vec3(sin(time) * 4, 0.2 + abs(sin(time * 8)) * 0.35, cos(time) * 3)", column: 1, row: 0, named: "Ball on the Track")
        let cameraSpot = sample.addMathExpression("vec3(sin(time - behind) * 4.2, height, cos(time - behind) * 3.2)", column: 1, row: 1, named: "Camera on the Track")
        let lookTarget = sample.addMathExpression("in ball: vec3; out spot = vec3(ball.x, 0.35, ball.z)", column: 2, row: 0, named: "Ignore the Bouncing")
        let aim = OrientationParts.addAim(sample, column: 3, row: 1, named: "Look at the Ball")
        let camera = sample.add(PerspectiveCameraNode(context: context), column: 4, row: 1, named: "Chase Camera")

        let ball = OrientationParts.addBall(sample, radius: 0.2, column: 4, row: 2)

        // Something to drive past: one pillar, at forty places
        let places = sample.addMathExpression("""
        [ translate(vec3(sin(i * 0.314) * (2 + mod(i, 2) * 3.4), 0.5 + 0.35 * sin(i * 5), cos(i * 0.314) * (1.4 + mod(i, 2) * 3))) for i in 0..<40 ]
        """, column: 1, row: 4, named: "Forty Spots")
        let placeStream = sample.add(ArrayToStreamNode(context: context, strategy: PortType.Transform), column: 2, row: 4, named: "To the Graphics Card")
        let pillarShape = sample.addBox(width: 0.3, height: 1.8, depth: 0.3, column: 2, row: 5, named: "Pillar Shape")
        let pillarLook = sample.addPhysicalMaterial(simd_float4(0.25, 0.45, 0.75, 1.0), roughness: 0.6, column: 3, row: 5, named: "Pillar Look")
        let pillars = sample.add(InstancedMeshNode(context: context), column: 4, row: 4, named: "Pillars")

        let floorShape = sample.add(PlaneGeometryNode(context: context), column: 2, row: 6, named: "Floor Shape")
        sample.set(floorShape, "inputPlane", to: "ZX")
        sample.set(floorShape, "inputWidth", to: Float(30.0))
        sample.set(floorShape, "inputHeight", to: Float(30.0))
        let floorLook = sample.addPhysicalMaterial(simd_float4(0.35, 0.35, 0.38, 1.0), roughness: 0.9, column: 3, row: 6, named: "Floor Look")
        let floor = sample.addMesh(floorShape, floorLook, column: 4, row: 5, named: "Floor")
        sample.set(floor, "inputDoubleSided", to: true)

        let light = sample.add(DirectionalLightNode(context: context, settings: LightShadowSettings(shadowResolution: 4096)), column: 4, row: 6, named: "Sunlight")
        sample.set(light, "inputPosition", to: simd_float3(4.0, 9.0, 5.0))
        sample.set(light, "inputIntensity", to: Float(2.5))
        sample.set(light, "inputShadowArea", to: Float(16.0))
        sample.set(light, "inputShadowStrength", to: Float(0.8))

        // A dim second light from the other side, so no pillar is ever solid black
        let sky = sample.add(DirectionalLightNode(context: context), column: 4, row: 7, named: "Sky Light")
        sample.set(sky, "inputPosition", to: simd_float3(-4.0, 3.0, -5.0))
        sample.set(sky, "inputColor", to: simd_float3(0.55, 0.7, 1.0))
        sample.set(sky, "inputIntensity", to: Float(0.8))
        sample.set(sky, "inputShadowStrength", to: Float(0.0))

        sample.connect(clock, "outputNumber", to: ballSpot, "time")
        sample.connect(clock, "outputNumber", to: cameraSpot, "time")
        sample.connect(delay, "output", to: cameraSpot, "behind")
        sample.connect(height, "output", to: cameraSpot, "height")
        sample.connect(ballSpot, "result", to: ball, "inputPosition")
        sample.connect(ballSpot, "result", to: lookTarget, "ball")
        sample.connect(lookTarget, "spot", to: aim, "inputTarget")
        sample.connect(cameraSpot, "result", to: aim, "inputPosition")
        sample.connect(cameraSpot, "result", to: camera, "inputPosition")
        sample.connect(aim, "outputOrientation", to: camera, "inputOrientation")
        sample.connect(places, "result", to: placeStream, "inputArray")
        sample.connect(placeStream, "outputStream", to: pillars, "inputTransforms")
        sample.connect(pillarShape, "outputGeometry", to: pillars, "inputGeometry")
        sample.connect(pillarLook, "outputMaterial", to: pillars, "inputMaterial")

        sample.publishControl(clock, "inputNumber", as: "Driving Speed")
        sample.publishControl(delay, "input", as: "How Far Behind")
        sample.publishControl(height, "input", as: "Camera Height")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Chase Camera

    A camera is just another thing with a *Position* and an *Orientation*. So everything in this topic works on cameras too, and a camera even looks down **-Z** already, so it needs **no Aim Offset**.

    ### Where the camera is

    It drives the **same track** as the ball, a moment **behind**. **Camera on the Track** takes the same clock and subtracts **How Far Behind**.

    ### Where it looks

    **Look at the Ball** aims from the camera's spot to the ball's.

    But the ball bounces, and a camera that nods along with every bounce makes people seasick. **Ignore the Bouncing** passes on the ball's X and Z, and holds the height still. Choosing what *not* to follow is half of good camera work.

    ### The pillars

    Without something to drive past, you couldn't tell the camera was moving. They're one box at forty places, drawn by an *Instanced Mesh*.
    """

    static let tryThis = """
    ### Try this

    1. Set **How Far Behind** to **-0.5**. The camera drives *ahead*, looking back.
    2. Try **0.15** for a racing game, or **3.14** for a camera across the track.
    3. Raise **Camera Height** to **5**: a helicopter.
    4. Wire **Ball on the Track** straight into the aim and feel the difference.
    5. Keep the camera still and only aim it: wire a fixed position into both of its *Position* wires. That's a camera operator on a tripod.
    """
}
