import Fabric
import simd

/// The steps most topics repeat: a shape with a look, a material in one color,
/// an image effect by its file. Each adds ordinary nodes; none hides a wire.
extension SampleBuilder
{
    /// A Mesh with its geometry and material already wired in.
    @discardableResult
    func addMesh(_ geometry: Node, _ material: Node, column: Int, row: Int, named friendlyName: String, at position: simd_float3 = .zero, inside subgraph: SubgraphNode? = nil) -> MeshNode
    {
        let mesh = self.add(MeshNode(context: self.context), column: column, row: row, named: friendlyName, inside: subgraph)
        self.set(mesh, "inputPosition", to: position)
        self.connect(geometry, "outputGeometry", to: mesh, "inputGeometry")
        self.connect(material, "outputMaterial", to: mesh, "inputMaterial")
        return mesh
    }

    /// A flat color that ignores lights.
    func addColorMaterial(_ color: simd_float4, column: Int, row: Int, named friendlyName: String, inside subgraph: SubgraphNode? = nil) -> BasicColorMaterialNode
    {
        let material = self.add(BasicColorMaterialNode(context: self.context), column: column, row: row, named: friendlyName, inside: subgraph)
        self.set(material, "inputColor", to: color)
        return material
    }

    /// A Color Material that draws each point as a round disc.
    func addDiscMaterial(_ color: simd_float4, pointSize: Float, column: Int, row: Int, named friendlyName: String) -> BasicColorMaterialNode
    {
        let material = self.add(BasicColorMaterialNode(context: self.context, settings: MaterialSettings(pointSprite: .disc)), column: column, row: row, named: friendlyName)
        self.set(material, "inputColor", to: color)
        self.set(material, "inputPointSize", to: pointSize)
        return material
    }

    /// A surface that reacts to lights the way real stuff does.
    func addPhysicalMaterial(_ color: simd_float4, roughness: Float, metallic: Float = 0.0, column: Int, row: Int, named friendlyName: String, inside subgraph: SubgraphNode? = nil) -> StandardMaterialNode
    {
        let material = self.add(StandardMaterialNode(context: self.context), column: column, row: row, named: friendlyName, inside: subgraph)
        self.set(material, "inputBaseColor", to: color)
        self.set(material, "inputRoughness", to: roughness)
        self.set(material, "inputMetallic", to: metallic)
        self.set(material, "inputOcclusion", to: Float(1.0))
        return material
    }

    /// Draws points as round discs: a Geometry Compose and its material in one
    /// column, and their Mesh in the next. Glowing discs add their light where they overlap.
    @discardableResult
    func addDiscs(at points: Fabric.Port, color: simd_float4, pointSize: Float, glowing: Bool = false, column: Int, row: Int, named friendlyName: String, position: simd_float3 = .zero) -> MeshNode
    {
        let shape = self.add(GeometryComposeNode(context: self.context), column: column, row: row, named: "Points to Dots")
        let material = self.addDiscMaterial(color, pointSize: pointSize, column: column, row: row + 1, named: "Dot Look")
        if glowing
        {
            self.set(material, "inputBlending", to: "Additive")
            self.set(material, "inputWriteDepth", to: false)
        }
        let mesh = self.addMesh(shape, material, column: column + 1, row: row, named: friendlyName, at: position)
        self.set(mesh, "inputCastsShadow", to: false)
        self.connect(points, to: self.port(shape, "inputPoints"))
        return mesh
    }

    /// Draws points as one ribbon through them, in the points' own colors if
    /// they have any: a Points to Line Geometry and its material in one column,
    /// and their Mesh in the next.
    @discardableResult
    func addLine(through points: Fabric.Port, color: simd_float4 = simd_float4(1.0, 1.0, 1.0, 1.0), width: Float, column: Int, row: Int, named friendlyName: String, position: simd_float3 = .zero) -> MeshNode
    {
        let shape = self.add(PointsToLineGeometryNode(context: self.context), column: column, row: row, named: "Points to Line")
        self.set(shape, "inputWidth", to: width)
        let material = self.addColorMaterial(color, column: column, row: row + 1, named: "Line Color")
        let mesh = self.addMesh(shape, material, column: column + 1, row: row, named: friendlyName, at: position)
        self.set(mesh, "inputCastsShadow", to: false)
        self.set(mesh, "inputDoubleSided", to: true)
        self.connect(points, to: self.port(shape, "inputPoints"))
        return mesh
    }

    /// Flat words, centred on `position`: a 2D Text Geometry, and its Mesh in the next column.
    /// `height` is the size of a line, in units. Many words can share one `look`.
    @discardableResult
    func addText(_ words: String, look: Node, height: Float, at position: simd_float3, column: Int, row: Int, named friendlyName: String, inside subgraph: SubgraphNode? = nil) -> TesselatedTextGeometryNode
    {
        let text = self.add(TesselatedTextGeometryNode(context: self.context), column: column, row: row, named: "\(friendlyName) Text", inside: subgraph)
        self.set(text, "inputText", to: words)
        let mesh = self.addMesh(text, look, column: column + 1, row: row, named: friendlyName, at: position, inside: subgraph)
        self.set(mesh, "inputScale", to: simd_float3(height, height, height))
        self.set(mesh, "inputCastsShadow", to: false)
        return text
    }

    /// A flat disc that ignores lights, such as a marker or a lamp.
    @discardableResult
    func addDot(radius: Float, look: Node, at position: simd_float3 = .zero, column: Int, row: Int, named friendlyName: String) -> MeshNode
    {
        let shape = self.add(CircleGeometryNode(context: self.context), column: column, row: row, named: "\(friendlyName) Shape")
        self.set(shape, "inputSize", to: radius)
        return self.addMesh(shape, look, column: column + 1, row: row, named: friendlyName, at: position)
    }

    /// A number that counts up by `rate` every second.
    func addClock(rate: Float, column: Int, row: Int, named friendlyName: String, inside subgraph: SubgraphNode? = nil) -> NumberIntegralNode
    {
        let clock = self.add(NumberIntegralNode(context: self.context), column: column, row: row, named: friendlyName, inside: subgraph)
        self.set(clock, "inputNumber", to: rate)
        return clock
    }

    func addMathExpression(_ expression: String, column: Int, row: Int, named friendlyName: String, inside subgraph: SubgraphNode? = nil) -> MathExpressionNode
    {
        self.add(MathExpressionNode(context: self.context, expression: expression), column: column, row: row, named: friendlyName, inside: subgraph)
    }

    func addSphere(radius: Float, column: Int, row: Int, named friendlyName: String? = nil, inside subgraph: SubgraphNode? = nil) -> SphereGeometryNode
    {
        let sphere = self.add(SphereGeometryNode(context: self.context), column: column, row: row, named: friendlyName, inside: subgraph)
        self.set(sphere, "inputRadius", to: radius)
        return sphere
    }

    /// A ring, by its radius and its tube's radius, both in units.
    func addRing(radius: Float, tubeRadius: Float, column: Int, row: Int, named friendlyName: String? = nil, inside subgraph: SubgraphNode? = nil) -> TorusGeometryNode
    {
        let ring = self.add(TorusGeometryNode(context: self.context), column: column, row: row, named: friendlyName, inside: subgraph)
        self.set(ring, "inputMajorRadius", to: radius)
        self.set(ring, "inputMinorRadius", to: tubeRadius)
        self.set(ring, "inputMinorResolution", to: 24)
        self.set(ring, "inputMajorResolution", to: 64)
        return ring
    }

    func addBox(width: Float, height: Float, depth: Float, column: Int, row: Int, named friendlyName: String? = nil, inside subgraph: SubgraphNode? = nil) -> BoxGeometryNode
    {
        let box = self.add(BoxGeometryNode(context: self.context), column: column, row: row, named: friendlyName, inside: subgraph)
        self.set(box, "inputWidthParam", to: width)
        self.set(box, "inputHeightParam", to: height)
        self.set(box, "inputDepthParam", to: depth)
        return box
    }

    /// An image effect or generator, by its shader's place in Fabric's resources,
    /// such as "Effects/ColorAdjust/Levels.metal". Two effects can share a name; no two share a path.
    func addImageEffect(_ shaderPath: String, column: Int, row: Int, named friendlyName: String? = nil, inside subgraph: SubgraphNode? = nil) -> Node
    {
        self.addRegisteredNode(describedAs: shaderPath, column: column, row: row, named: friendlyName, inside: subgraph) { wrapper in
            wrapper.fileURL?.absoluteURL.path(percentEncoded: false).hasSuffix("/" + shaderPath) ?? false
        }
    }

    /// A node by the name the node browser lists it under, for the few whose class isn't public.
    func addRegisteredNode(listedAs nodeName: String, column: Int, row: Int, named friendlyName: String? = nil, inside subgraph: SubgraphNode? = nil) -> Node
    {
        self.addRegisteredNode(describedAs: nodeName, column: column, row: row, named: friendlyName, inside: subgraph) { $0.nodeName == nodeName }
    }

    private func addRegisteredNode(describedAs description: String, column: Int, row: Int, named friendlyName: String?, inside subgraph: SubgraphNode?, where matches: (NodeClassWrapper) -> Bool) -> Node
    {
        do
        {
            guard let wrapper = try NodeRegistry.shared.availableNodes.first(where: matches) else
            {
                fatalError("The node registry has no '\(description)'.")
            }

            return self.add(try wrapper.initializeNode(context: self.context), column: column, row: row, named: friendlyName, inside: subgraph)
        }
        catch
        {
            fatalError("Could not make '\(description)': \(error)")
        }
    }
}

/// The colors most samples draw with.
enum SampleColors
{
    static let white = simd_float4(1.0, 1.0, 1.0, 1.0)
    static let grey = simd_float4(0.35, 0.36, 0.4, 1.0)
    static let blue = simd_float4(0.15, 0.55, 1.0, 1.0)
    static let orange = simd_float4(1.0, 0.45, 0.1, 1.0)
    static let green = simd_float4(0.3, 0.85, 0.45, 1.0)
    static let pink = simd_float4(1.0, 0.3, 0.65, 1.0)
    static let yellow = simd_float4(1.0, 0.85, 0.2, 1.0)
}

/// Models and images the samples load, relative to a sample's own folder, the way
/// Fabric saves them. A topic's folder is three steps below the folder that holds Assets,
/// both in Fabric-Samples and in Fabric Editor's resources.
enum SampleAssets
{
    private static let assets = "../../../Assets"

    static let gyroscopeModel = "\(assets)/Models/Magical_gyroscope.usdz"
    static let torusPointCloud = "\(assets)/Point Clouds/torus.ply"
    static let knotSplats = "\(assets)/Gaussian Splats/knot.splat"
    /// The 360° photo every environment sample shares.
    static let studioEnvironment = "\(assets)/Environments/brown_photostudio_02_2k.hdr"
}
