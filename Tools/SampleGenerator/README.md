# Sample Generator

Builds the **Getting Started** and **Topics** sample documents with Fabric's procedural graph API, so every node, port and wire comes from Fabric's own registry, never from hand-edited JSON.

It doubles as a worked example of building graphs in code:

- `SampleCatalog.swift`: every sample, and the folder each one is written to.
- `SampleLesson.swift`: what a sample provides, a file name and a recipe.
- `SampleBuilder.swift`: the small surface every lesson uses. It adds a node at a grid cell, sets a parameter, connects two ports, publishes controls to the Inspector, and adds a Markdown note beside the grid. When it writes the document it sizes every column and row to the nodes in it, so nothing overlaps and edges line up, then reopens the result to check it.
- `SampleBuilder+Scenes.swift`: the steps many samples share, such as a mesh with its material, or an image effect by name.
- `GettingStarted/` and `Topics/`: one file per sample, in folders named and numbered like the ones they're written to.

This is a standalone package outside Fabric's own targets, so it never builds or runs with Fabric's tests.

## Run

From the Fabric checkout root (Fabric-Samples must be checked out as its submodule):

```bash
swift run --package-path "Fabric-Samples/Tools/SampleGenerator" SampleGenerator
```

That writes to `Fabric-Samples/Temp`. To write somewhere else, give a folder:

```bash
swift run --package-path "Fabric-Samples/Tools/SampleGenerator" SampleGenerator ~/Desktop/Samples
```

If any of the files already exist, the run stops before writing anything. Add `--overwrite` to replace them. Only files the catalog names are ever replaced; nothing is deleted.

Each document is reopened after encoding, and the run stops with a message naming the node and port if anything doesn't match the registry.

## Moving samples into `Samples`

The output folders mirror `Fabric-Samples/Samples`, so a generated file can be moved to the same place there. `Showcase` is made by hand, and the generator never writes there. Some samples load a photo or a model from `Fabric-Samples/Assets` by a path relative to the document, so those files are only found when the samples sit at that folder depth inside `Fabric-Samples`.

## Adding or editing a sample

Add a `SampleLesson` file and one line in `SampleCatalog`, or change an existing lesson, then run again. Don't edit generated `.fabric` files by hand: the next `--overwrite` run replaces them. Notes are Markdown strings at the bottom of each lesson file.
