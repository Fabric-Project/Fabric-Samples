import Foundation
import Metal
import Fabric
import Satin

// Writes every sample in SampleCatalog into an output folder:
//
//   SampleGenerator [output folder] [--overwrite]
//
// The output folder defaults to Fabric-Samples/Temp, never to Fabric-Samples/Samples.
// Files already there stop the run before anything is written, unless --overwrite is given.

// This file sits at Fabric-Samples/Tools/SampleGenerator/Sources/SampleGenerator/main.swift.
let fabricSamplesDirectory = URL(filePath: #filePath)
    .deletingLastPathComponent()   // SampleGenerator (sources)
    .deletingLastPathComponent()   // Sources
    .deletingLastPathComponent()   // SampleGenerator (package)
    .deletingLastPathComponent()   // Tools
    .deletingLastPathComponent()   // Fabric-Samples

let overwriteFlag = "--overwrite"
let arguments = CommandLine.arguments.dropFirst()
let allowsOverwriting = arguments.contains(overwriteFlag)
let folderArguments = arguments.filter { $0 != overwriteFlag }

guard folderArguments.count <= 1, !folderArguments.contains(where: { $0.hasPrefix("-") }) else
{
    print("Usage: SampleGenerator [output folder] [\(overwriteFlag)]")
    exit(EXIT_FAILURE)
}

let outputDirectory = folderArguments.first.map { URL(filePath: $0, directoryHint: .isDirectory) }
    ?? fabricSamplesDirectory.appending(path: "Temp", directoryHint: .isDirectory)

guard let device = MTLCreateSystemDefaultDevice() else
{
    fatalError("SampleGenerator needs a Metal device to build Fabric nodes.")
}

// Top-level code runs on the main thread, but Swift 5 mode doesn't treat it as
// main-actor isolated; Fabric's graph and node APIs are main-actor bound.
try MainActor.assumeIsolated
{
    let existingFiles = SampleCatalog.folders.flatMap { folder in
        folder.lessons
            .map { outputDirectory.appending(path: folder.path).appending(path: $0.fileName) }
            .filter { FileManager.default.fileExists(atPath: $0.path(percentEncoded: false)) }
    }

    guard existingFiles.isEmpty || allowsOverwriting else
    {
        print("Nothing written. These files already exist; pass \(overwriteFlag) to replace them, or choose another output folder:")
        existingFiles.forEach { print("  \($0.path(percentEncoded: false))") }
        exit(EXIT_FAILURE)
    }

    for folder in SampleCatalog.folders
    {
        let directory = outputDirectory.appending(path: folder.path, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        for lesson in folder.lessons
        {
            // Each lesson gets a fresh context and graph, exactly like a new document.
            let context = Context(device: device, sampleCount: 1, colorPixelFormat: .bgra8Unorm)
            try lesson.build(SampleBuilder(context: context)).write(named: lesson.fileName, into: directory)
        }
    }
}
