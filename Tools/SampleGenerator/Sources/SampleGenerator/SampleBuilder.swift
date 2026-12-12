import Foundation
import CoreGraphics
import Fabric
import Satin

/// Builds one sample graph with Fabric's procedural API, then writes it as a
/// `.fabric` document. Every lesson in `SampleCatalog` is written against this
/// small surface, so each one reads as a plain recipe: add nodes, set values,
/// connect ports, publish controls, leave notes.
///
/// Layout is a measured grid. A lesson gives each node a column (a step left to
/// right in the signal flow) and a row (a lane down the canvas). When the
/// document is written, every column is as wide as its widest node and every
/// row as tall as its tallest, so nodes never overlap and their left and top
/// edges line up. Notes sit in bands around the grid: left, right, above or below.
@MainActor
final class SampleBuilder
{
    /// Where a note sits relative to the grid of nodes in its graph.
    enum NotePlacement
    {
        /// Stacked down the left of the grid: read first.
        case left
        /// Stacked down the right of the grid: read after the nodes.
        case right
        /// Side by side in a band across the top.
        case above
        /// Side by side in a band across the bottom.
        case below
    }

    static let columnGap: CGFloat = 80
    static let rowGap: CGFloat = 40
    static let noteGap: CGFloat = 60
    static let leftNoteWidth: CGFloat = 560
    static let sideNoteWidth: CGFloat = 460

    private struct GridSlot: Hashable
    {
        let column: Int
        let row: Int
    }

    private struct PendingNote
    {
        let note: Note
        let placement: NotePlacement
    }

    let context: Context
    let graph: Graph

    private var gridSlots: [ObjectIdentifier: GridSlot] = [:]
    private var pendingNotes: [ObjectIdentifier: [PendingNote]] = [:]

    init(context: Context)
    {
        self.context = context
        self.graph = Graph(context: context)
    }

    // MARK: - Nodes

    /// Adds `node` to `graph`, or to `subgraph`'s inner graph when one is
    /// given, in a grid cell, with an optional friendly name.
    @discardableResult
    func add<NodeClass: Node>(_ node: NodeClass,
                              column: Int,
                              row: Int,
                              named friendlyName: String? = nil,
                              inside subgraph: SubgraphNode? = nil) -> NodeClass
    {
        node.userName = friendlyName
        self.targetGraph(subgraph).addNode(node)
        self.place(node, column: column, row: row)
        return node
    }

    /// Adds `node` to the top-level graph at an exact canvas point, outside
    /// the grid. Only the messy half of lesson 10 wants this.
    @discardableResult
    func add<NodeClass: Node>(_ node: NodeClass, at point: CGPoint, named friendlyName: String? = nil) -> NodeClass
    {
        node.userName = friendlyName
        self.graph.addNode(node)
        self.pin(node, at: point)
        return node
    }

    /// Takes a node out of the grid and leaves it at an exact canvas point.
    func pin(_ node: Node, at point: CGPoint)
    {
        self.gridSlots[ObjectIdentifier(node)] = nil
        node.offset = CGSize(width: point.x, height: point.y)
    }

    /// Puts a node already in a graph into a grid cell, as a node that
    /// `Graph.createSubgraph` made or moved needs.
    func place(_ node: Node, column: Int, row: Int)
    {
        self.gridSlots[ObjectIdentifier(node)] = GridSlot(column: column, row: row)
    }

    private func targetGraph(_ subgraph: SubgraphNode?) -> Graph
    {
        subgraph?.subGraph ?? self.graph
    }

    // MARK: - Ports

    /// The port registered under `registryKey`, or a fatal error naming the
    /// node and its ports, so a renamed port shows up at generation time
    /// rather than as a silently missing wire in the document.
    func port(_ node: Node, _ registryKey: String) -> Fabric.Port
    {
        guard let port = node.findPort(named: registryKey, as: Fabric.Port.self) else
        {
            fatalError("\(node.debugDescription) has no port registered as '\(registryKey)'. It has: \(node.ports.map(\.name))")
        }

        return port
    }

    /// Sets the resting value of a parameter-backed inlet.
    func set<Value: PortValueRepresentable & Codable & Hashable>(_ node: Node, _ registryKey: String, to value: Value)
    {
        guard let parameterPort = node.findPort(named: registryKey, as: ParameterPort<Value>.self) else
        {
            fatalError("\(node.debugDescription) has no \(Value.self) parameter registered as '\(registryKey)'.")
        }

        parameterPort.value = value
    }

    /// Connects an outlet to an inlet, both named by registry key, in the
    /// graph both nodes live in.
    func connect(_ outletNode: Node, _ outletKey: String, to inletNode: Node, _ inletKey: String)
    {
        self.connect(self.port(outletNode, outletKey), to: self.port(inletNode, inletKey))
    }

    /// Connects an outlet to an inlet in the graph both their nodes live in.
    /// For nodes that expose typed ports, such as Cursor's.
    func connect(_ outlet: Fabric.Port, to inlet: Fabric.Port)
    {
        let outletNodeName = outlet.node?.debugDescription ?? "an unowned port"
        let inletNodeName = inlet.node?.debugDescription ?? "an unowned port"

        guard let owningGraph = outlet.node?.graph,
              owningGraph === inlet.node?.graph,
              owningGraph.connect(outlet, to: inlet) != nil
        else
        {
            fatalError("Could not connect \(outletNodeName).\(outlet.name) to \(inletNodeName).\(inlet.name)")
        }
    }

    // MARK: - Publishing

    /// Publishes an unwired, parameter-backed inlet of a node in the top-level
    /// graph, the way the port's right-click Publish does. It then shows as a
    /// control in the Inspector's Published section, whatever is selected.
    /// Call it after wiring: connecting an inlet unpublishes it.
    func publishControl(_ node: Node, _ registryKey: String, as publishedName: String)
    {
        let controlPort = self.port(node, registryKey)

        guard node.graph === self.graph else
        {
            fatalError("\(node.debugDescription) is not in the top-level graph, so '\(publishedName)' would not show in the Inspector.")
        }

        guard controlPort.kind == .Inlet, controlPort.parameter != nil, controlPort.connectedPorts.isEmpty else
        {
            fatalError("\(node.debugDescription).\(registryKey) must be an unwired parameter inlet to publish as '\(publishedName)'.")
        }

        controlPort.published = true
        controlPort.publishedName = publishedName
        self.graph.rebuildPublishedParameterGroup()
    }

    /// Publishes a port of a node inside `subgraph`, the way the editor's port
    /// menu does, and returns the port the Sub Graph shows for it outside.
    /// A Sub Graph has no ports of its own: everything it shows is published.
    @discardableResult
    func publish(_ innerNode: Node, _ registryKey: String, as publishedName: String, from subgraph: SubgraphNode) -> Fabric.Port
    {
        let innerPort = self.port(innerNode, registryKey)
        innerPort.published = true
        innerPort.publishedName = publishedName
        subgraph.subGraph.rebuildPublishedParameterGroup()

        guard let outerPort = subgraph.ports.first(where: { $0.id == innerPort.id }) else
        {
            fatalError("\(subgraph.debugDescription) did not show published port '\(publishedName)'. It has: \(subgraph.ports.map(\.name))")
        }

        return outerPort
    }

    // MARK: - Notes

    /// Adds a Markdown note in a band around the grid. Its size is worked out
    /// from its text when the document is written.
    func note(_ markdown: String, _ placement: NotePlacement, inside subgraph: SubgraphNode? = nil)
    {
        let note = Note(note: markdown, rect: .zero)
        let owningGraph = self.targetGraph(subgraph)
        owningGraph.addNote(note)
        self.pendingNotes[ObjectIdentifier(owningGraph), default: []].append(PendingNote(note: note, placement: placement))
    }

    // MARK: - Layout

    /// Lays out `graph` and every Sub Graph inside it, at any depth.
    private func layOut(_ graph: Graph)
    {
        self.layOutGrid(of: graph)

        for node in graph.nodes
        {
            if let subgraph = node as? SubgraphNode
            {
                self.layOut(subgraph.subGraph)
            }
        }
    }

    /// Sizes each column to its widest node and each row to its tallest, puts
    /// every node at the top-left of its cell, then arranges the notes around
    /// the grid.
    private func layOutGrid(of graph: Graph)
    {
        let placedNodes: [(node: Node, slot: GridSlot)] = graph.nodes.compactMap { node in
            self.gridSlots[ObjectIdentifier(node)].map { (node, $0) }
        }

        var columnWidths: [Int: CGFloat] = [:]
        var rowHeights: [Int: CGFloat] = [:]
        var occupiedSlots: [GridSlot: Node] = [:]
        for (node, slot) in placedNodes
        {
            if let neighbour = occupiedSlots.updateValue(node, forKey: slot)
            {
                fatalError("\(node.debugDescription) and \(neighbour.debugDescription) are both at column \(slot.column), row \(slot.row).")
            }

            columnWidths[slot.column] = max(columnWidths[slot.column] ?? 0, node.nodeSize.width)
            rowHeights[slot.row] = max(rowHeights[slot.row] ?? 0, node.nodeSize.height)
        }

        let columnLefts = Self.leadingEdges(of: columnWidths, gap: Self.columnGap)
        let rowTops = Self.leadingEdges(of: rowHeights, gap: Self.rowGap)

        for (node, slot) in placedNodes
        {
            guard let left = columnLefts[slot.column], let top = rowTops[slot.row] else { continue }
            // A node's offset is its centre.
            node.offset = CGSize(width: left + node.nodeSize.width / 2, height: top + node.nodeSize.height / 2)
        }

        let gridWidth = Self.span(of: columnWidths, gap: Self.columnGap)
        let gridHeight = Self.span(of: rowHeights, gap: Self.rowGap)

        self.arrangeNotes(self.pendingNotes[ObjectIdentifier(graph)] ?? [], gridWidth: gridWidth, gridHeight: gridHeight)
    }

    private func arrangeNotes(_ notes: [PendingNote], gridWidth: CGFloat, gridHeight: CGFloat)
    {
        var leftTop: CGFloat = 0
        var rightTop: CGFloat = 0

        for pending in notes where pending.placement == .left
        {
            let height = Self.estimatedHeight(of: pending.note.note, width: Self.leftNoteWidth)
            pending.note.rect = CGRect(x: -Self.noteGap - Self.leftNoteWidth, y: leftTop, width: Self.leftNoteWidth, height: height)
            leftTop += height + Self.rowGap
        }

        for pending in notes where pending.placement == .right
        {
            let height = Self.estimatedHeight(of: pending.note.note, width: Self.sideNoteWidth)
            pending.note.rect = CGRect(x: gridWidth + Self.noteGap, y: rightTop, width: Self.sideNoteWidth, height: height)
            rightTop += height + Self.rowGap
        }

        for placement in [NotePlacement.above, .below]
        {
            let band = notes.filter { $0.placement == placement }
            guard !band.isEmpty else { continue }

            let width = max(Self.sideNoteWidth, (gridWidth - Self.columnGap * CGFloat(band.count - 1)) / CGFloat(band.count))
            let bandHeight = band.map { Self.estimatedHeight(of: $0.note.note, width: width) }.max() ?? 0
            let top = placement == .above ? -Self.noteGap - bandHeight : gridHeight + Self.noteGap

            for (index, pending) in band.enumerated()
            {
                pending.note.rect = CGRect(x: CGFloat(index) * (width + Self.columnGap), y: top, width: width, height: bandHeight)
            }
        }
    }

    /// The leading edge of each column or row, in order, with `gap` between them.
    private static func leadingEdges(of sizes: [Int: CGFloat], gap: CGFloat) -> [Int: CGFloat]
    {
        var edges: [Int: CGFloat] = [:]
        var edge: CGFloat = 0

        for index in sizes.keys.sorted()
        {
            edges[index] = edge
            edge += (sizes[index] ?? 0) + gap
        }

        return edges
    }

    private static func span(of sizes: [Int: CGFloat], gap: CGFloat) -> CGFloat
    {
        guard !sizes.isEmpty else { return 0 }
        return sizes.values.reduce(0, +) + gap * CGFloat(sizes.count - 1)
    }

    /// A generous guess at how tall a note's Markdown renders at `width`, so a
    /// note opens without a scroll bar and without a lot of empty space.
    private static func estimatedHeight(of markdown: String, width: CGFloat) -> CGFloat
    {
        let padding: CGFloat = 48
        let charactersPerLine = max(20, (width - padding) / 7.2)

        let textHeight = markdown.split(separator: "\n", omittingEmptySubsequences: false).reduce(CGFloat(0)) { height, line in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { return height + 10 }
            if trimmed.hasPrefix("# ") { return height + 44 }
            if trimmed.hasPrefix("### ") { return height + 34 }

            let wrappedLines = (CGFloat(trimmed.count) / charactersPerLine).rounded(.up)
            return height + wrappedLines * 21
        }

        return (textHeight + padding).rounded(.up)
    }

    // MARK: - Writing

    /// Lays the graph out, encodes it the way the Fabric Editor saves it,
    /// opens the result again to prove it loads, and writes it into `directory`.
    func write(named fileName: String, into directory: URL) throws
    {
        self.layOut(self.graph)

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted]
        let documentData = try encoder.encode(self.graph)

        let decoder = JSONDecoder()
        decoder.context = DecoderContext(documentContext: self.context)
        let reopenedGraph = try decoder.decode(Graph.self, from: documentData)

        let publishedCount = self.graph.getPublishedPorts().count
        guard reopenedGraph.nodes.count == self.graph.nodes.count,
              reopenedGraph.connections.count == self.graph.connections.count,
              reopenedGraph.notes.count == self.graph.notes.count,
              reopenedGraph.getPublishedPorts().count == publishedCount
        else
        {
            fatalError("\(fileName) did not reopen intact: \(reopenedGraph.nodes.count)/\(self.graph.nodes.count) nodes, \(reopenedGraph.connections.count)/\(self.graph.connections.count) connections, \(reopenedGraph.notes.count)/\(self.graph.notes.count) notes, \(reopenedGraph.getPublishedPorts().count)/\(publishedCount) published")
        }

        let fileURL = directory.appending(path: fileName)
        try documentData.write(to: fileURL, options: .atomic)
        let publishedNames = self.graph.getPublishedPorts().map(\.displayName).joined(separator: ", ")
        print("Wrote \(fileName): \(self.graph.nodes.count) nodes, \(self.graph.connections.count) connections, \(self.graph.notes.count) notes. Published: \(publishedNames)")
    }
}
