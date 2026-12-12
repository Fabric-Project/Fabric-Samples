import Fabric
import simd

/// The time, the date and a stopwatch, each a different way of writing seconds.
@MainActor
enum WhatTimeIsIt: SampleLesson
{
    static let fileName = "03 - What Time Is It.fabric"

    static func build(_ sample: SampleBuilder) -> SampleBuilder
    {
        let context = sample.context

        let now = sample.add(TimestampNode(context: context), column: 0, row: 0, named: "Now")
        let clock = sample.add(TimestampFormatterNode(context: context), column: 1, row: 0, named: "As a Clock")
        sample.set(clock, "inputFormat", to: "HH:mm:ss")
        let date = sample.add(TimestampFormatterNode(context: context), column: 1, row: 1, named: "As a Date")
        sample.set(date, "inputFormat", to: "EEEE d MMMM yyyy")
        let running = sample.add(CurrentTimeNode(context: context), column: 0, row: 2, named: "Since We Started")
        let stopwatch = sample.add(TimecodeFormatterNode(context: context), column: 1, row: 2, named: "As a Stopwatch")

        let white = sample.addColorMaterial(SampleColors.white, column: 2, row: 3, named: "White")
        let gold = sample.addColorMaterial(SampleColors.yellow, column: 2, row: 4, named: "Gold")
        let lines: [(name: String, source: Node, outlet: String, look: Node, height: Float, up: Float, font: String)] = [
            ("Clock", clock, "outputPort", white, 0.5, 0.35, "Menlo"),
            ("Date", date, "outputPort", gold, 0.15, -0.15, "Helvetica"),
            ("Stopwatch", stopwatch, "outputPort", white, 0.15, -0.6, "Menlo"),
        ]
        for (row, line) in lines.enumerated()
        {
            let text = sample.addText("", look: line.look, height: line.height, at: simd_float3(0.0, line.up, 0.0), column: 2, row: row, named: line.name)
            sample.set(text, "inputFont", to: line.font)
            sample.connect(line.source, line.outlet, to: text, "inputText")
        }

        sample.connect(now, "outputSeconds", to: clock, "inputSeconds")
        sample.connect(now, "outputSeconds", to: date, "inputSeconds")
        sample.connect(running, "outputNumber", to: stopwatch, "inputTime")

        sample.publishControl(clock, "inputFormat", as: "Clock Format")
        sample.publishControl(date, "inputFormat", as: "Date Format")

        sample.note(introduction, .left)
        sample.note(tryThis, .right)

        return sample
    }

    static let introduction = """
    # What Time Is It?

    **Now** (*Timestamp*) gives the time as computers keep it: the number of seconds since the start of 1970. Right now that's well over a billion, which isn't much help when you're late.

    A **Timestamp Formatter** writes it the way people read it. You tell it how, with letters:

    | Letters | Means | Example |
    |---|---|---|
    | `HH` | Hour, 00–23 | 09 |
    | `h` and `a` | Hour, 1–12, and AM or PM | 9 AM |
    | `mm` | Minutes | 05 |
    | `ss` | Seconds | 42 |
    | `EEEE` | Day of the week | Friday |
    | `d` | Day | 7 |
    | `MMMM` | Month | March |
    | `yyyy` | Year | 2026 |

    Careful: `mm` is *minutes* and `MM` is *months*.

    ### The stopwatch

    **Since We Started** (*Graph Time*) counts from when the graph began. **As a Stopwatch** (*Timecode Formatter*) writes it as hours, minutes, seconds and **frames**, the way film editors do.

    ### Why Menlo?

    In most fonts a **1** is thinner than an **8**, so a clock wobbles as it ticks. *Menlo* gives every character the same width.
    """

    static let tryThis = """
    ### Try this

    1. Set **Clock Format** to `h:mm a`.
    2. Set **Date Format** to `yyyy-MM-dd`.
    3. Change **Clock Text**'s *Font* to **Helvetica** and watch it wobble.
    4. Want the hands of a clock? *Number Remap* 0–60 seconds to 0–360 degrees, and turn a box with it.
    """
}
