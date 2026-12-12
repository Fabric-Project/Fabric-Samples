import Fabric
import simd

/// Geometry + Material = Mesh, with the plainest shape there is.
/// From the older "1b - Basic Color Plane".
@MainActor
enum BasicColorPlane: SampleLesson
{
    static let fileName = "01 - Basic Color Plane.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let plane = sample.add(PlaneGeometryNode(context: sample.context), column: 0, row: 0, named: "Shape")
        let color = sample.addColorMaterial(simd_float4(0.2, 0.22, 0.8, 1.0), column: 0, row: 1, named: "Surface")
        let mesh = sample.addMesh(plane, color, column: 1, row: 0, named: "Plane")
        sample.set(mesh, "inputDoubleSided", to: true)
        sample.set(mesh, "inputCullingMode", to: "None")

        sample.publishControl(plane, "inputWidth", as: "Width")
        sample.publishControl(plane, "inputHeight", as: "Height")
        sample.publishControl(color, "inputColor", as: "Color")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Basic Color Plane

    Nearly everything you see in Fabric is drawn by a **Mesh**, and a Mesh needs two things:

    - **Geometry**: the shape. Here, a flat rectangle.
    - **Material**: how the surface looks. Here, one solid color.

    The Mesh also decides *where* the shape goes: its **Position**, **Scale** and **Orientation**.

    ### Both sides, please

    Fabric normally skips the back of a surface, because you can't see the back of a solid object. A plane has no inside, so if you turned it around it would vanish. This Mesh has *Double Sided* on and *Culling Mode* set to **None**, so it shows from both sides.

    ### Changing values

    1. Click a node on the canvas.
    2. Look at the Inspector on the right.
    3. Change a value and watch the Viewer.
    """

    static let tryThis = """
    ### Try this

    1. Change **Color**, **Width** and **Height** in the Inspector's *Published* section.
    2. Open the Sidebar and find the *Geometry* nodes. Add a **Circle Geometry** and wire it into **Plane**'s *Geometry* instead.
    3. Add a **UV Material** and wire it into *Material*. It paints each spot by where it sits on the shape.
    """
}
