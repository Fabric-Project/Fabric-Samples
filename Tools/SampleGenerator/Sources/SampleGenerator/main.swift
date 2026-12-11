import Foundation
import Metal
import Fabric
import Satin

// Writes the Getting Started samples into Fabric-Samples/Getting Started.
// This file sits at Fabric-Samples/Tools/SampleGenerator/Sources/SampleGenerator/main.swift.
let fabricSamplesDirectory = URL(filePath: #filePath)
    .deletingLastPathComponent()   // SampleGenerator (sources)
    .deletingLastPathComponent()   // Sources
    .deletingLastPathComponent()   // SampleGenerator (package)
    .deletingLastPathComponent()   // Tools
    .deletingLastPathComponent()   // Fabric-Samples

let coreConceptsDirectory = fabricSamplesDirectory
    .appending(path: "Getting Started/", directoryHint: .isDirectory)

guard let device = MTLCreateSystemDefaultDevice() else
{
    fatalError("SampleGenerator needs a Metal device to build Fabric nodes.")
}

try FileManager.default.createDirectory(at: coreConceptsDirectory, withIntermediateDirectories: true)

// Each lesson gets a fresh context and graph, exactly like a new document.
@MainActor
func makeSampleBuilder() -> SampleBuilder
{
    SampleBuilder(context: Context(device: device, sampleCount: 1, colorPixelFormat: .bgra8Unorm))
}

// Top-level code runs on the main thread, but Swift 5 mode doesn't treat it as
// main-actor isolated; Fabric's graph and node APIs are main-actor bound.
try MainActor.assumeIsolated
{
    try GraphExecutionBasics.build(makeSampleBuilder()).write(named: GraphExecutionBasics.fileName, into: coreConceptsDirectory)
    try ColorCodedTypesAndCasting.build(makeSampleBuilder()).write(named: ColorCodedTypesAndCasting.fileName, into: coreConceptsDirectory)
    try CoordinateSpacesAndTransforms.build(makeSampleBuilder()).write(named: CoordinateSpacesAndTransforms.fileName, into: coreConceptsDirectory)
    try RangeMappingAndMath.build(makeSampleBuilder()).write(named: RangeMappingAndMath.fileName, into: coreConceptsDirectory)
    try TimeLFOsAndTweening.build(makeSampleBuilder()).write(named: TimeLFOsAndTweening.fileName, into: coreConceptsDirectory)
    try InputSmoothingAndFiltering.build(makeSampleBuilder()).write(named: InputSmoothingAndFiltering.fileName, into: coreConceptsDirectory)
    try RoutingWithSwitchAndGate.build(makeSampleBuilder()).write(named: RoutingWithSwitchAndGate.fileName, into: coreConceptsDirectory)
    try WorkingWithArrays.build(makeSampleBuilder()).write(named: WorkingWithArrays.fileName, into: coreConceptsDirectory)
    try StreamsAndInstances.build(makeSampleBuilder()).write(named: StreamsAndInstances.fileName, into: coreConceptsDirectory)
    try SubgraphsAndCanvasNotes.build(makeSampleBuilder()).write(named: SubgraphsAndCanvasNotes.fileName, into: coreConceptsDirectory)
}
