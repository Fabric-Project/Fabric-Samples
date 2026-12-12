import Fabric
import simd

/// Metal and plastic, each from mirror smooth to chalky, in a lit studio.
@MainActor
enum MetalAndRoughness: SampleLesson
{
    static let fileName = "06 - Metal and Roughness.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let studioPhoto = sample.add(ImageProviderNode(context: context), column: 0, row: 0, named: "Photo of a Studio")
        sample.set(studioPhoto, "inputFilePathParam", to: SampleAssets.studioEnvironment)
        let studio = sample.add(EnvironmentNode(context: context), column: 1, row: 0, named: "Studio")
        sample.connect(studioPhoto, "outputTexturePort", to: studio, "inputEnvironmentTexture")

        let shape = sample.addSphere(radius: 0.26, column: 0, row: 0, named: "Ball Shape", inside: studio)
        let surfaces: [(name: String, color: simd_float4, metallic: Float, height: Float)] = [
            ("Metal", simd_float4(1.0, 0.77, 0.34, 1.0), 1.0, 0.36),
            ("Plastic", simd_float4(0.05, 0.35, 0.85, 1.0), 0.0, -0.36),
        ]
        for (surfaceIndex, surface) in surfaces.enumerated()
        {
            for step in 0..<5
            {
                let roughness = Float(step) * 0.25
                let row = surfaceIndex * 5 + step
                let look = sample.addPhysicalMaterial(surface.color, roughness: roughness, metallic: surface.metallic, column: 1, row: row, named: "\(surface.name), Rough \(roughness)", inside: studio)
                sample.addMesh(shape, look, column: 2, row: row, named: "\(surface.name) Ball \(step + 1)", at: simd_float3(Float(step - 2) * 0.64, surface.height, 0.0), inside: studio)
            }
        }

        sample.publishControl(studio, "inputEnvironmentIntensity", as: "Studio Brightness")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)
        sample.note(insideNote, .left, inside: studio)

        return sample
    }

    static let introduction = """
    # Metal and Roughness

    Two sliders on a **Physical Material** make most of the surfaces in the world.

    ### Left to right: Roughness

    **Smooth** on the left, like a mirror or a wet stone. **Rough** on the right, like chalk or cloth. Rough surfaces reflect just as much light, but scatter it, so the reflection blurs until you can't see it.

    ### Top and bottom: Metallic

    - **1, top**: gold, copper, steel. They have no color of their own. They **tint what they reflect**.
    - **0, bottom**: plastic, wood, paint, skin. They show their own color, with *white* reflections on top.

    Real things are nearly always one or the other. In-between values are for dust and rust.

    ### Metal needs something to reflect

    In an empty black scene, metal is black. These balls sit inside **Studio**, a *Skybox Subgraph Node* that surrounds them with a photo of a real room. The *Image Based Lighting* sample explains it.

    > **Seeing black?** The photo is in `Fabric-Samples/Assets/Environments`. If you moved this document, choose the file again in **Photo of a Studio**.
    """

    static let tryThis = """
    ### Try this

    Double-click **Studio**, and change the *Base Color* of a **Metal**:

    1. **Gold:** `1.0, 0.77, 0.34`
    2. **Copper:** `0.95, 0.64, 0.54`
    3. **Silver:** `0.97, 0.96, 0.91`
    4. Add a **Point Light** inside and watch the highlight: a tiny dot on the left, a wide glow on the right.
    5. Give *Roughness Texture* a noise image for fingerprints and scratches.
    """

    static let insideNote = """
    ### Inside the Studio

    Ten materials, one shape. Each one changes just a single number from its neighbour, so you can see exactly what that number does.

    The names say what's set: **Metal, Rough 0.25** has *Metallic* 1 and *Roughness* 0.25.
    """
}
