// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Iteration support for Graph types.

///|
/// Returns an array of all live node indices.
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// g.add_node("A")
/// g.add_node("B")
/// let nodes = g.node_indices()
/// assert_eq!(nodes.length(), 2)
/// ```
pub fn[N, E] Graph::node_indices(self : Graph[N, E]) -> Array[NodeIndex] {
  let result : Array[NodeIndex] = []
  for i in 0..<self.nodes.length() {
    match self.nodes[i] {
      Some(_) => result.push(NodeIndex::{ index: i })
      None => ()
    }
  }
  result
}

///|
/// Returns an array of all live edge indices.
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// let a = g.add_node(1)
/// let b = g.add_node(2)
/// g.add_edge(a, b, 10)
/// let edges = g.edge_indices()
/// assert_eq!(edges.length(), 1)
/// ```
pub fn[N, E] Graph::edge_indices(self : Graph[N, E]) -> Array[EdgeIndex] {
  let result : Array[EdgeIndex] = []
  for i in 0..<self.edges.length() {
    match self.edges[i] {
      Some(_) => result.push(EdgeIndex::{ index: i })
      None => ()
    }
  }
  result
}
