import Fabric
import simd

/// A local model describes a held camera frame, and the words are drawn over it.
/// From the older "03 - Vision Language Model". Generate starts off, so opening
/// the document never starts a large download.
@MainActor
enum VisionLanguageModel: SampleLesson
{
    static let fileName = "04 - Vision Language Model.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let camera = CameraAndImageProcessing.addCamera(sample, column: 0, row: 0)
        let hold = sample.add(SampleAndHoldNode(context: context, portType: .Image), column: 1, row: 0, named: "Hold This Frame")

        let model = sample.add(LocalVLMNode(context: context), column: 2, row: 0, named: "Describe It")
        sample.set(model, "inputPrompt", to: "Describe this image in one sentence.")

        let wrap = sample.add(StringWrapNode(context: context), column: 3, row: 0, named: "Wrap the Words")
        let wordsShape = sample.add(TesselatedTextGeometryNode(context: context), column: 4, row: 0, named: "Words Shape")
        sample.set(wordsShape, "inputFont", to: "Avenir")
        let white = sample.addColorMaterial(simd_float4(1.0, 1.0, 1.0, 1.0), column: 4, row: 1, named: "White")
        let words = sample.addMesh(wordsShape, white, column: 5, row: 0, named: "Words", at: simd_float3(0.0, 0.0, 0.1))
        sample.set(words, "inputScale", to: simd_float3(repeating: 0.07))

        let statusShape = sample.add(TesselatedTextGeometryNode(context: context), column: 4, row: 2, named: "Status Shape")
        let status = sample.addMesh(statusShape, white, column: 5, row: 2, named: "Model Status", at: simd_float3(0.0, -0.5, 0.1))
        sample.set(status, "inputScale", to: simd_float3(repeating: 0.04))

        let backdrop = KeypointOverlay.addBackdrop(sample, column: 5, row: 1)
        sample.set(backdrop, "inputColor", to: simd_float4(0.5, 0.5, 0.5, 1.0))

        sample.connect(camera, "outputTexturePort", to: hold, "inputValue")
        sample.connect(hold, "outputValue", to: model, "inputTexturePort")
        sample.connect(hold, "outputValue", to: backdrop, "inputImage")
        sample.connect(model, "outputPort", to: wrap, "inputPort")
        sample.connect(wrap, "outputPort", to: wordsShape, "inputText")
        sample.connect(model, "outputModel", to: statusShape, "inputText")

        sample.publishControl(hold, "inputSample", as: "Update the Frame")
        sample.publishControl(model, "inputPrompt", as: "Prompt")
        sample.publishControl(model, "inputGenerate", as: "Generate")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # Vision Language Model

    A **vision language model** (VLM) reads a picture *and* words. Show it an image, ask a question, and it answers in text. This one runs entirely on your Mac.

    ### Before you start

    Double-click **Describe It** to choose a model. The first time, it has to **download from Hugging Face**, which can be several gigabytes. Big models also need a lot of memory, and some won't run on every Mac. Start with the smallest.

    Nothing downloads until you switch on **Generate**.

    ### How it flows

    1. **Hold This Frame** (*Sample and Hold*) lets the camera through while **Update the Frame** is on, and freezes it when off. A model takes a moment to think, so give it a picture that stays put.
    2. **Describe It** answers your **Prompt** about that picture.
    3. **Wrap the Words** breaks the answer into short lines.
    4. The text becomes geometry, and a Mesh draws it.

    The small line at the bottom shows what the model is doing.

    \(CameraAndImageProcessing.cameraHelp)
    """

    static let tryThis = """
    ### Try this

    1. Switch off **Update the Frame**, then switch on **Generate**.
    2. Change the **Prompt**: *"What's the mood?"*, *"List the colors."*, *"Write a haiku about this."*
    3. Replace **Camera** with an **Image Provider** and ask about a photo.
    4. Ask for one word, then use a **String Comparison** to make something happen when it's the right one.
    """
}
