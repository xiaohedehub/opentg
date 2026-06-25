// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Core types for the graph library.

//----------------------------------------------------------------------
// Index types
//----------------------------------------------------------------------

///|
/// An opaque handle identifying a node in a graph.
///
/// NodeIndex values are small integers wrapped in a struct
/// for type safety — they cannot accidentally be used where
/// an EdgeIndex is expected.
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// let a = g.add_node("A")
/// let b = g.add_node("B")
/// assert_eq!(a.index, 0)
/// assert_eq!(b.index, 1)
/// ```
pub(all) struct NodeIndex {
  index : Int
} derive(Eq, Hash, Compare, Default, Debug)

///|
/// An opaque handle identifying an edge in a graph.
pub(all) struct EdgeIndex {
  index : Int
} derive(Eq, Hash, Compare, Default, Debug)

//----------------------------------------------------------------------
// Graph type enum
//----------------------------------------------------------------------

///|
/// Whether a graph is directed or undirected.
///
/// Controls the behavior of `add_edge` and neighbor iteration:
///
/// * `Directed`: edges go from source to target only
/// * `Undirected`: edges are bidirectional
pub(all) enum GraphType {
  Directed
  Undirected
} derive(Eq, Debug)
//----------------------------------------------------------------------
// Internal data structures
//----------------------------------------------------------------------

///|
/// Internal: stores one edge's endpoints and weight.
struct Edge[E] {
  source : NodeIndex
  target : NodeIndex
  weight : E
}

///|
/// Internal: one entry in the adjacency list.
/// Stores the edge index and neighbor node index for quick access.
struct AdjEntry {
  edge : EdgeIndex
  neighbor : NodeIndex
}

//----------------------------------------------------------------------
// Graph: the main data structure
//----------------------------------------------------------------------

///|
/// A generic graph with arbitrary node and edge weights, supporting
/// both directed and undirected modes.
///
/// Storage is adjacency-list based:
///
/// * Nodes are stored in a growable array, indexed by `NodeIndex`
/// * Edges are stored in a growable array, indexed by `EdgeIndex`
/// * Adjacency: one array of `AdjEntry` per node slot
///
/// Node and Edge indices remain stable as long as the element
/// is not removed. When a node or edge is removed, its slot
/// may be reused by a future addition.
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// let a = g.add_node("A")
/// let b = g.add_node("B")
/// g.add_edge(a, b, 42)
/// assert_eq!(g.node_count(), 2)
/// assert_eq!(g.edge_count(), 1)
/// ```
pub(all) struct Graph[N, E] {
  mut nodes : Array[N?]
  mut edges : Array[Edge[E]?]
  mut adj : Array[Array[AdjEntry]]
  mut node_count : Int
  mut edge_count : Int
  mut next_node_idx : Int
  mut next_edge_idx : Int
  mut free_nodes : Array[NodeIndex]
  mut free_edges : Array[EdgeIndex]
  ty : GraphType
}
