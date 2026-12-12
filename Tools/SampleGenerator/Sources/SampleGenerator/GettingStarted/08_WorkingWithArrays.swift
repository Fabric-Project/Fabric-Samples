import Fabric
import simd

/// Lesson 08: arrays, before streams. Make a list of positions, mix it up, take
/// the first and last items, count it, and walk through it one item at a time.
/// Only single items are drawn; drawing every item at once is lesson 09.
@MainActor
enum WorkingWithArrays: SampleLesson
{
    static let fileName = "08 - Working with Arrays.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        // Make a list: five positions in a line, then maybe mix up their order
        let fiveSpots = sample.add(ArrayRangeInterpolateNode(context: context, portType: .Vector3), column: 0, row: 0, named: "Five Spots")
        sample.set(fiveSpots, "inputFrom", to: simd_float3(-0.9, -0.2, 0.0))
        sample.set(fiveSpots, "inputTo", to: simd_float3(0.9, -0.2, 0.0))
        sample.set(fiveSpots, "inputCount", to: 5)

        let mixUp = sample.add(ArrayShuffleNode(context: context, portType: .Vector3), column: 1, row: 0, named: "Mix Up")

        // Row 0 and 1: the first and last items
        let first = sample.add(ArrayFirstValueNode(context: context, portType: .Vector3), column: 2, row: 0, named: "First")
        let last = sample.add(ArrayLastValueNode(context: context, portType: .Vector3), column: 2, row: 1, named: "Last")

        let spotGeometry = sample.add(SphereGeometryNode(context: context), column: 3, row: 0)
        sample.set(spotGeometry, "inputRadius", to: Float(0.1))

        let firstLook = sample.add(BasicColorMaterialNode(context: context), column: 4, row: 0, named: "Red Look")
        sample.set(firstLook, "inputColor", to: simd_float4(1.0, 0.35, 0.3, 1.0))

        let lastLook = sample.add(BasicColorMaterialNode(context: context), column: 4, row: 1, named: "Blue Look")
        sample.set(lastLook, "inputColor", to: simd_float4(0.3, 0.6, 1.0, 1.0))

        let firstBall = sample.add(MeshNode(context: context), column: 5, row: 0, named: "First Ball")
        let lastBall = sample.add(MeshNode(context: context), column: 5, row: 1, named: "Last Ball")

        sample.connect(fiveSpots, "outputArray", to: mixUp, "inputPort")
        sample.connect(mixUp, "outputPort", to: first, "inputPort")
        sample.connect(mixUp, "outputPort", to: last, "inputPort")
        sample.connect(first, "outputPort", to: firstBall, "inputPosition")
        sample.connect(last, "outputPort", to: lastBall, "inputPosition")
        sample.connect(spotGeometry, "outputGeometry", to: firstBall, "inputGeometry")
        sample.connect(spotGeometry, "outputGeometry", to: lastBall, "inputGeometry")
        sample.connect(firstLook, "outputMaterial", to: firstBall, "inputMaterial")
        sample.connect(lastLook, "outputMaterial", to: lastBall, "inputMaterial")

        // Rows 2 and 3: count the list, then walk through it one item at a time
        let howMany = sample.add(ArrayCountNode(context: context, portType: .Vector3), column: 2, row: 2, named: "How Many")

        let pickOne = sample.add(ArrayIndexValueNode(context: context, portType: .Vector3), column: 4, row: 2, named: "Pick One")

        let pickedBall = sample.add(MeshNode(context: context), column: 5, row: 2, named: "Picked Ball")

        let sweep = sample.add(NumberLFONode(context: context), column: 2, row: 3, named: "Sweep")
        sample.set(sweep, "inputWaveform", to: "Sawtooth Up")
        sample.set(sweep, "inputPeriod", to: Float(5.0))

        let itemNumber = sample.add(NumberRemapNode(context: context), column: 3, row: 2, named: "0–1 to Item Number")

        let pickedLook = sample.add(BasicColorMaterialNode(context: context), column: 4, row: 3, named: "Yellow Look")
        sample.set(pickedLook, "inputColor", to: simd_float4(1.0, 0.85, 0.25, 1.0))

        let pickedGeometry = sample.add(SphereGeometryNode(context: context), column: 3, row: 3)
        sample.set(pickedGeometry, "inputRadius", to: Float(0.16))

        sample.connect(mixUp, "outputPort", to: howMany, "inputPort")
        sample.connect(sweep, "outputValue", to: itemNumber, "inputNumber")
        sample.connect(howMany, "outputPort", to: itemNumber, "inputNewMaxNumber")
        sample.connect(mixUp, "outputPort", to: pickOne, "inputPort")
        sample.connect(itemNumber, "outputNumber", to: pickOne, "inputIndexParam")
        sample.connect(pickOne, "outputPort", to: pickedBall, "inputPosition")
        sample.connect(pickedGeometry, "outputGeometry", to: pickedBall, "inputGeometry")
        sample.connect(pickedLook, "outputMaterial", to: pickedBall, "inputMaterial")

        sample.publishControl(fiveSpots, "inputCount", as: "How Many Spots")
        sample.publishControl(fiveSpots, "inputFrom", as: "Line Start")
        sample.publishControl(fiveSpots, "inputTo", as: "Line End")
        sample.publishControl(mixUp, "inputShuffle", as: "Shuffle")
        sample.publishControl(sweep, "inputPeriod", as: "Walk Seconds")

        sample.note(introduction, .left)
        sample.note(endsNote, .right)
        sample.note(walkNote, .right)
        sample.note(tryThis, .below)

        return sample
    }

    static let introduction = """
    # 08 · Arrays: A List of Things

    So far every wire carried **one** thing: one number, one position. A wire can also carry an **array**: a list of things of the same kind, in order.

    ### Making a list

    **Five Spots** (an *Array Range Interpolate*) makes a list of positions in an even line, from *Line Start* to *Line End*. With 5 items you get the two ends and three in between.

    You can't see the spots themselves. An array is just information, like a shopping list. Something has to *use* it before anything shows up.

    ### Numbered from 0

    Every item has a number, called its **index**. Computers count from **0**, so five items are numbered:

    **0, 1, 2, 3, 4**

    The first item is 0 and the last is 4, one less than how many there are. Everybody trips over this once!

    ### Array nodes

    Array nodes work on the whole list at once:

    - **Shuffle** mixes up the order. Here it's called **Mix Up**.
    - **First** and **Last** take one item from either end.
    - **Count** tells you how many items there are.
    - **Value at Index** pulls out item number *N*. Here it's called **Pick One**.

    There are more in the node browser: Reverse, Append, Subarray and friends.
    """

    static let endsNote = """
    ### First and last

    **First** gives item 0 to the **red ball**. **Last** gives the final item to the **blue ball**. In order, that's the left and right ends of the line.

    Switch on **Shuffle** in the Inspector and the list is mixed up: now *first* and *last* can be any two spots. Same nodes, different list.
    """

    static let walkNote = """
    ### Walking through the list

    The **yellow ball** visits every item in turn:

    1. **Sweep** (an LFO set to *Sawtooth Up*) ramps from 0 to 1 again and again.
    2. **How Many** (*Array Count*) counts the items: 5.
    3. **0–1 to Item Number** stretches the ramp from 0 up to 5.
    4. **Pick One** takes the item with that number.

    *Pick One*'s **Index** wants a whole number and gets one with decimals, so Fabric rounds it **down**: lesson 02's automatic conversion. Anything from 0 to 0.99 becomes item 0, 1 to 1.99 becomes item 1, and so on up to 4.99, item 4. Each item gets an equal turn, and the ramp starts over just before it would reach 5.

    Because the count is *measured*, not typed in, the walk keeps working however long the list gets.
    """

    static let tryThis = """
    ### Try this

    1. In the Inspector's **Published** section, set **How Many Spots** to **12**. The yellow ball now makes twelve stops, and you didn't change anything else.
    2. Switch **Shuffle** on and off. The ends jump around, and the yellow ball zig-zags instead of marching.
    3. Make the line slope: set **Line End**'s Y to **0.6**.
    4. Set **How Many Spots** to **1**. First and Last are now the same item!
    5. Wondering how to draw *every* item at once, without a Mesh each? That's lesson 09.
    """
}
