# Sample Generator

Builds the **Getting Started** sample documents with Fabric's procedural graph API, so every node, port and wire comes from Fabric's own registry, never from hand-edited JSON.

It doubles as a worked example of building graphs in code:

- `SampleBuilder.swift`: the small surface every lesson uses. It adds a node at a grid cell, sets a parameter, connects two ports, publishes controls to the Inspector, and adds a Markdown note beside the grid. When it writes the document it sizes every column and row to the nodes in it, so nothing overlaps and edges line up, then reopens the result to check it.
- `CoreConcepts/`: one file per lesson in `Getting Started/01_Core_Concepts`.

This is a standalone package outside Fabric's own targets, so it never builds or runs with Fabric's tests.

## Run

From the Fabric checkout root (Fabric-Samples must be checked out as its submodule):

```bash
swift run --package-path "Fabric-Samples/Tools/SampleGenerator" SampleGenerator
```

It rewrites every file in `Getting Started/01_Core_Concepts`. Each document is reopened after encoding, and the run stops with a message naming the node and port if anything doesn't match the registry.

## Editing a lesson

Change the lesson's Swift file and run again. Don't edit the `.fabric` files by hand: the next run overwrites them. Notes are Markdown strings at the bottom of each lesson file.
