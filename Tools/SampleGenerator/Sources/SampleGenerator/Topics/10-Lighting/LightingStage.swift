import Fabric
import simd

/// The set the Lighting samples share: a seamless studio backdrop, three plain
/// shapes that show light well, and a camera looking slightly down at them.
@MainActor
enum LightingStage
{
    /// The floor's height. Objects stand on it.
    static let floorHeight: Float = -0.5

    /// Where the back wall stands. The floor comes forward from it.
    static let wallDepth: Float = -2.5

    /// A floor that curves up into a back wall, like a photographer's studio.
    /// Fills two columns and two rows.
    static func addBackdrop(_ sample: SampleBuilder, color: simd_float4 = simd_float4(0.6, 0.6, 0.6, 1.0), column: Int, row: Int, inside subgraph: SubgraphNode? = nil)
    {
        let shape = sample.add(CycloramaGeometryNode(context: sample.context), column: column, row: row, named: "Backdrop Shape", inside: subgraph)
        sample.set(shape, "inputWidth", to: Float(14.0))
        sample.set(shape, "inputLength", to: Float(7.0))
        sample.set(shape, "inputDepth", to: Float(6.0))
        let look = sample.addPhysicalMaterial(color, roughness: 0.9, column: column, row: row + 1, named: "Backdrop Look", inside: subgraph)
        let backdrop = sample.addMesh(shape, look, column: column + 1, row: row, named: "Backdrop", at: simd_float3(0.0, Self.floorHeight, Self.wallDepth), inside: subgraph)
        sample.set(backdrop, "inputDoubleSided", to: true)
    }

    /// A ball, a box and a cone in one plain material. Fills two columns and four rows.
    static func addThreeShapes(_ sample: SampleBuilder, column: Int, row: Int)
    {
        let look = sample.addPhysicalMaterial(simd_float4(0.85, 0.85, 0.85, 1.0), roughness: 0.4, column: column, row: row + 3, named: "Plain Look")

        let ballShape = sample.addSphere(radius: 0.4, column: column, row: row, named: "Ball Shape")
        sample.addMesh(ballShape, look, column: column + 1, row: row, named: "Ball", at: simd_float3(-1.1, Self.floorHeight + 0.4, 0.0))

        let boxShape = sample.addBox(width: 0.65, height: 0.65, depth: 0.65, column: column, row: row + 1, named: "Box Shape")
        let quarterTurn = sample.add(ComposeOrientationNode(context: sample.context, strategy: OrientationCompositionMode.euler), column: column + 1, row: row + 3, named: "Turn the Box")
        sample.set(quarterTurn, "inputY", to: Float(35.0))
        let box = sample.addMesh(boxShape, look, column: column + 1, row: row + 1, named: "Box", at: simd_float3(0.0, Self.floorHeight + 0.325, 0.0))
        sample.connect(quarterTurn, "outputOrientation", to: box, "inputOrientation")

        let coneShape = sample.add(ConeGeometryNode(context: sample.context), column: column, row: row + 2, named: "Cone Shape")
        sample.set(coneShape, "inputRadius", to: Float(0.4))
        sample.set(coneShape, "inputHeight", to: Float(0.9))
        sample.set(coneShape, "inputAngularResolution", to: 48)
        sample.addMesh(coneShape, look, column: column + 1, row: row + 2, named: "Cone", at: simd_float3(1.1, Self.floorHeight + 0.45, 0.0))
    }

    /// A still camera, a little above the set. Fills two columns and one row.
    static func addCamera(_ sample: SampleBuilder, at position: simd_float3 = simd_float3(0.0, 1.1, 5.0), column: Int, row: Int)
    {
        let aim = sample.add(ComposeOrientationNode(context: sample.context, strategy: OrientationCompositionMode.target), column: column, row: row, named: "Look at the Set")
        sample.set(aim, "inputPosition", to: position)
        sample.set(aim, "inputTarget", to: simd_float3.zero)
        let camera = sample.add(PerspectiveCameraNode(context: sample.context), column: column + 1, row: row, named: "Camera")
        sample.set(camera, "inputPosition", to: position)
        sample.connect(aim, "outputOrientation", to: camera, "inputOrientation")
    }

    /// A Point Light that reaches the whole set.
    static func addPointLight(_ sample: SampleBuilder, color: simd_float3, intensity: Float, at position: simd_float3, shadows: Float, column: Int, row: Int, named friendlyName: String, inside subgraph: SubgraphNode? = nil) -> PointLightNode
    {
        let light = sample.add(PointLightNode(context: sample.context), column: column, row: row, named: friendlyName, inside: subgraph)
        sample.set(light, "inputPosition", to: position)
        sample.set(light, "inputColor", to: color)
        sample.set(light, "inputIntensity", to: intensity)
        sample.set(light, "inputRadius", to: Float(100.0))
        sample.set(light, "inputShadowStrength", to: shadows)
        return light
    }

    /// A Spot Light with a soft edge, aimed at `target`.
    static func addSpotLight(_ sample: SampleBuilder, color: simd_float3, intensity: Float, at position: simd_float3, aimedAt target: simd_float3 = .zero, innerAngle: Float, outerAngle: Float, column: Int, row: Int, named friendlyName: String) -> SpotLightNode
    {
        let light = sample.add(SpotLightNode(context: sample.context, settings: LightShadowSettings(shadowResolution: 2048)), column: column, row: row, named: friendlyName)
        sample.set(light, "inputPosition", to: position)
        sample.set(light, "inputLookAt", to: target)
        sample.set(light, "inputColor", to: color)
        sample.set(light, "inputIntensity", to: intensity)
        sample.set(light, "inputRadius", to: Float(50.0))
        sample.set(light, "inputAngleInner", to: innerAngle)
        sample.set(light, "inputAngleOuter", to: outerAngle)
        sample.set(light, "inputShadowStrength", to: Float(0.9))
        return light
    }
}
