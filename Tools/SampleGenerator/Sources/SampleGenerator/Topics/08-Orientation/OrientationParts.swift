import Fabric
import simd

/// The pieces the Orientation samples share: something that points, something
/// to point at, and light to see them by.
@MainActor
enum OrientationParts
{
    static let pointerColor = SampleColors.blue
    static let ballColor = SampleColors.orange

    /// A cone, so its tip shows which way it points. It is built pointing up.
    static func addPointerShape(_ sample: SampleBuilder, radius: Float = 0.1, height: Float = 0.45, column: Int, row: Int, inside subgraph: SubgraphNode? = nil) -> ConeGeometryNode
    {
        let shape = sample.add(ConeGeometryNode(context: sample.context), column: column, row: row, named: "Pointer Shape", inside: subgraph)
        sample.set(shape, "inputRadius", to: radius)
        sample.set(shape, "inputHeight", to: height)
        sample.set(shape, "inputAngularResolution", to: 32)
        return shape
    }

    /// The quarter turn that tips an upright cone over, so a Target aims its tip.
    static func addTipFirst(_ sample: SampleBuilder, column: Int, row: Int, inside subgraph: SubgraphNode? = nil) -> ComposeOrientationNode
    {
        let tipFirst = sample.add(ComposeOrientationNode(context: sample.context, strategy: OrientationCompositionMode.euler), column: column, row: row, named: "Tip First", inside: subgraph)
        sample.set(tipFirst, "inputX", to: Float(-90.0))
        return tipFirst
    }

    /// An Orientation Compose that faces a target.
    static func addAim(_ sample: SampleBuilder, column: Int, row: Int, named friendlyName: String, inside subgraph: SubgraphNode? = nil) -> ComposeOrientationNode
    {
        sample.add(ComposeOrientationNode(context: sample.context, strategy: OrientationCompositionMode.target), column: column, row: row, named: friendlyName, inside: subgraph)
    }

    /// The bright ball everything looks at.
    static func addBall(_ sample: SampleBuilder, radius: Float = 0.08, column: Int, row: Int) -> MeshNode
    {
        let shape = sample.addSphere(radius: radius, column: column - 1, row: row, named: "Ball Shape")
        let look = sample.addPhysicalMaterial(Self.ballColor, roughness: 0.4, column: column - 1, row: row + 1, named: "Ball Look")
        return sample.addMesh(shape, look, column: column, row: row, named: "Ball")
    }

    /// One light over the viewer's shoulder.
    static func addLight(_ sample: SampleBuilder, column: Int, row: Int) -> DirectionalLightNode
    {
        let light = sample.add(DirectionalLightNode(context: sample.context), column: column, row: row, named: "Light")
        sample.set(light, "inputPosition", to: simd_float3(1.0, 1.5, 5.0))
        sample.set(light, "inputIntensity", to: Float(2.5))
        return light
    }
}
