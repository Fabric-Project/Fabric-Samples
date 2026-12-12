import Fabric
import simd

/// Two hand-drawn curves, one for each axis, read by a looping playhead.
/// From the older "2c - Timeline", with its motion retimed into a clean loop.
@MainActor
enum TimelineKeyframes: SampleLesson
{
    static let fileName = "03 - Timeline.fabric"

    static let acrossTrack = "Across"
    static let heightTrack = "Height"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let clock = sample.add(NumberIntegralNode(context: context), column: 0, row: 0, named: "Playback Speed")
        sample.set(clock, "inputNumber", to: Float(1.0))

        let playhead = sample.add(NumberBinaryOperator(context: context), column: 1, row: 0, named: "Playhead")
        sample.set(playhead, "inputParam", to: "Modulo")
        sample.set(playhead, "inputNumber2", to: duration)

        // Across drifts over and back; Height bounces three times, lower each time.
        let tracks = [
            track(named: acrossTrack, keyframes: [(0.0, 0.0), (2.0, 1.0), (4.0, 0.0)]),
            track(named: heightTrack, keyframes: [(0.0, 0.0), (0.5, 1.0), (1.0, 0.0), (1.5, 0.7), (2.0, 0.0), (2.5, 0.45), (3.0, 0.0), (4.0, 0.0)]),
        ]
        let timeline = sample.add(TimelineNode(context: context, duration: duration, tracks: tracks), column: 2, row: 0, named: "Keyframes")

        let across = sample.add(NumberRemapNode(context: context), column: 3, row: 0, named: "0–1 to Across")
        sample.set(across, "inputNewMinNumber", to: Float(-1.0))
        let height = sample.add(NumberRemapNode(context: context), column: 3, row: 1, named: "0–1 to Height")
        sample.set(height, "inputNewMinNumber", to: Float(-0.6))
        sample.set(height, "inputNewMaxNumber", to: Float(0.7))

        let spot = sample.add(ComposeVectorNode(context: context, strategy: VectorType.float3), column: 4, row: 0, named: "Spot")

        let shape = sample.add(CircleGeometryNode(context: context), column: 4, row: 1, named: "Dot Shape")
        sample.set(shape, "inputSize", to: Float(0.1))
        let look = sample.addColorMaterial(simd_float4(1.0, 0.8, 0.25, 1.0), column: 4, row: 2, named: "Dot Color")
        let dot = sample.addMesh(shape, look, column: 5, row: 0, named: "Dot")

        sample.connect(clock, "outputNumber", to: playhead, "inputNumber1")
        sample.connect(playhead, "outputNumber", to: timeline, "inputTime")
        sample.connect(timeline, acrossTrack, to: across, "inputNumber")
        sample.connect(timeline, heightTrack, to: height, "inputNumber")
        sample.connect(across, "outputNumber", to: spot, "inputComponent0")
        sample.connect(height, "outputNumber", to: spot, "inputComponent1")
        sample.connect(spot, "outputVector", to: dot, "inputPosition")

        sample.publishControl(clock, "inputNumber", as: "Playback Speed")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let duration: Float = 4.0

    private static func track(named name: String, keyframes: [(time: Float, value: Float)]) -> TimelineTrack
    {
        var track = TimelineTrack(name: name, duration: duration)
        track.keyframes = keyframes.map { TimelineKeyframe(time: $0.time, value: $0.value) }
        return track
    }

    static let introduction = """
    # Timeline

    Noise and LFOs run on their own. A **Timeline** lets you decide exactly what happens, and when.

    ### Tracks and keyframes

    Double-click **Keyframes** to open it. Each **track** is a curve, and each dot on a curve is a **keyframe**: *at this time, be this value*. Fabric fills in the rest. Drag a keyframe's handles to change how the curve enters and leaves it.

    Every track becomes an output on the node, named after the track. This one has two:

    - **Across** drifts over and back.
    - **Height** bounces, a little lower each time.

    ### The playhead

    A Timeline doesn't play by itself. It shows you its value at whatever **Time** you give it. **Playback Speed** counts seconds and **Playhead** (a *Modulo*) wraps them back to 0 after 4, the Timeline's length, so it loops.

    That's useful: anything that makes a number can be the playhead. Scrub it with a slider, a MIDI knob, or the mouse.

    ### 0 to 1

    Tracks always run from 0 to 1. The **Number Remap** nodes stretch that to fit the screen.
    """

    static let tryThis = """
    ### Try this

    1. Open **Keyframes** and drag a *Height* keyframe. Watch the dot follow.
    2. Set **Playback Speed** to **-1** to play it backwards, or **0.25** for slow motion.
    3. Scrub it by hand: unwire **Playhead** from **Keyframes** and slide *Time* yourself.
    4. Add a third track and wire it into **Dot Color** or **Dot Shape**'s *Size*.
    """
}
