import Fabric
import simd

/// A ready-made shape taken apart, its corners pushed around by noise, and put
/// back together. From the older "Streams 08 - Bend Existing Geometry".
@MainActor
enum BendExistingGeometry: SampleLesson
{
    static let fileName = "08 - Bend Existing Geometry.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context
        let position = PointAttributeSettings(attribute: .position, customAttribute: PointsCustomAttribute(name: "custom", components: 1))

        let sheet = sample.add(PlaneGeometryNode(context: context), column: 0, row: 0, named: "Flat Sheet")
        sample.set(sheet, "inputWidth", to: Float(2.2))
        sample.set(sheet, "inputHeight", to: Float(1.3))
        sample.set(sheet, "inputResolutionWidth", to: 48)
        sample.set(sheet, "inputResolutionHeight", to: 28)

        let apart = sample.add(GeometryDecomposeNode(context: context), column: 1, row: 0, named: "Take It Apart")
        let positions = sample.add(GetPointAttributeNode(context: context, settings: position), column: 2, row: 0, named: "Where the Corners Are")
        let clock = sample.add(NumberIntegralNode(context: context), column: 2, row: 1, named: "Noise Speed")
        sample.set(clock, "inputNumber", to: Float(0.25))
        let push = sample.add(StreamNoiseNode(context: context, strategy: PortType.Vector3), column: 3, row: 1, named: "Push")
        sample.set(push, "inputFrequency", to: Float(1.6))
        sample.set(push, "inputAmplitude", to: Float(0.12))
        sample.set(push, "inputCurl", to: false)
        let moved = sample.add(StreamMathNode(context: context, sources: ["b": .stream], initialStrategy: PortType.Vector3.rawValue), column: 4, row: 0, named: "Corners + Push")
        let newPoints = sample.add(SetPointAttributeNode(context: context, settings: position), column: 5, row: 0, named: "Put Corners Back")

        let together = sample.add(GeometryComposeNode(context: context), column: 6, row: 0, named: "Join Them Up Again")
        sample.set(together, "inputPrimitiveType", to: "Triangle")
        let sheetLook = sample.add(UVMaterialNode(context: context), column: 6, row: 1, named: "UV Colors")
        let bentSheet = sample.addMesh(together, sheetLook, column: 7, row: 0, named: "Bent Sheet")
        sample.set(bentSheet, "inputDoubleSided", to: true)
        sample.set(bentSheet, "inputCastsShadow", to: false)
        sample.addDiscs(at: sample.port(newPoints, "outputPoints"), color: simd_float4(1.0, 1.0, 1.0, 1.0), pointSize: 4.0, column: 6, row: 2, named: "Corners", position: simd_float3(0.0, 0.0, 0.01))

        sample.connect(sheet, "outputGeometry", to: apart, "inputGeometry")
        sample.connect(apart, "outputPoints", to: positions, "inputPoints")
        sample.connect(positions, "outputStream", to: push, "inputPositions")
        sample.connect(clock, "outputNumber", to: push, "inputTime")
        sample.connect(positions, "outputStream", to: moved, "inputA")
        sample.connect(push, "outputNoise", to: moved, "inputB")
        sample.connect(apart, "outputPoints", to: newPoints, "inputPoints")
        sample.connect(moved, "outputStream", to: newPoints, "inputStream")
        sample.connect(newPoints, "outputPoints", to: together, "inputPoints")
        sample.connect(apart, "outputConnectivity", to: together, "inputConnectivity")

        sample.publishControl(push, "inputAmplitude", as: "Push Amount")
        sample.publishControl(push, "inputFrequency", as: "Push Detail")
        sample.publishControl(clock, "inputNumber", as: "Push Speed")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Bend Existing Geometry

    Every shape in Fabric is two things:

    - **Points**: where the corners are, plus extras like colors and texture coordinates.
    - **Connectivity**: which corners join up into triangles.

    **Take It Apart** (*Geometry Decompose*) splits them. Now you can move the corners and keep the joins. It's like pulling on a net: the knots move, but the same strings stay tied.

    1. **Where the Corners Are** pulls out just the positions.
    2. **Push** (*Stream Noise*) makes a small nudge for each. Neighbours get *similar* nudges, so the sheet ripples instead of shattering.
    3. **Corners + Push** adds them.
    4. **Put Corners Back** swaps in the new positions and leaves all the extras alone. That's why the colors stay stuck to the sheet.
    5. **Join Them Up Again** uses the *original* joins.

    The white dots show the corners.
    """

    static let tryThis = """
    ### Try this

    1. Raise **Push Amount** to **0.5**. Then raise **Push Detail**.
    2. Swap **Flat Sheet** for **3D Text Geometry**, **IcoSphere Geometry** or a model.
    3. Lower the sheet's *Resolution* to **4**. A shape can only bend where it has corners!
    4. Set **Join Them Up Again**'s *Primitive* to **Line**.

    > **Lighting will look wrong** on a bent shape. Each corner also stores which way it faces, and bending doesn't update that. *UV Colors* ignores lights, so it doesn't matter here.
    """
}
