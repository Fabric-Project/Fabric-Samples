import Fabric
import simd

/// An animated 3D model from a file, played in a loop by its own length.
/// From the older "3d - Model".
@MainActor
enum LoadingAModel: SampleLesson
{
    static let fileName = "03 - Loading a Model.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let playback = sample.add(NumberIntegralNode(context: context), column: 0, row: 0, named: "Playback Speed")
        sample.set(playback, "inputNumber", to: Float(1.0))
        let loop = sample.add(NumberBinaryOperator(context: context), column: 1, row: 0, named: "Loop at the End")
        sample.set(loop, "inputParam", to: "Modulo")

        let model = sample.add(ModelMeshNode(context: context), column: 2, row: 0, named: "Model")
        sample.set(model, "inputFilePathParam", to: SampleAssets.gyroscopeModel)
        sample.set(model, "inputScale", to: simd_float3(repeating: 0.01))

        let light = sample.add(DirectionalLightNode(context: context), column: 2, row: 1, named: "Light")
        sample.set(light, "inputPosition", to: simd_float3(3.0, 4.0, 3.0))
        sample.set(light, "inputIntensity", to: Float(2.5))
        sample.set(light, "inputShadowStrength", to: Float(1.0))
        sample.set(light, "inputShadowRadius", to: Float(4.0))

        sample.connect(playback, "outputNumber", to: loop, "inputNumber1")
        sample.connect(model, "outputDuration", to: loop, "inputNumber2")
        sample.connect(loop, "outputNumber", to: model, "inputTime")

        sample.publishControl(playback, "inputNumber", as: "Playback Speed")
        sample.publishControl(model, "inputScale", as: "Model Scale")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Loading a Model

    **Model Mesh** loads a 3D file, made in Blender, Cinema 4D or anything that exports USD. It brings its own geometry and materials, so nothing needs wiring into it. It just needs a light.

    ### Playing its animation

    Some models move. A Model Mesh doesn't play by itself: it poses at whatever **Time** you give it, in seconds.

    It also tells you how long its animation lasts, on its **Duration** output. So:

    1. **Playback Speed** counts seconds.
    2. **Loop at the End** (*Modulo*) wraps them at *Duration*.
    3. The result goes into *Time*.

    Yes, the model feeds its own Duration back around. Swap in another file and the loop fixes itself.

    ### Too big? Too small?

    Files disagree about units. One program's 1 is a metre, another's is a centimetre. This model is huge, so *Scale* is **0.01**. The *Center & Fit* switch does the sizing for you.
    """

    static let tryThis = """
    ### Try this

    1. Set **Playback Speed** to **3**, or **-1** to run it backwards.
    2. Click **Model** and choose your own file in *File Path*. You can also drag a model onto the canvas.
    3. Switch on *Center & Fit* and set the scale back to *(1, 1, 1)*.
    4. Wire an **Orientation Compose** into *Orientation* to turn it around.

    > **Seeing nothing?** The file is in `Fabric-Samples/Assets/Models`. If you moved this document, choose the file again.
    """
}
