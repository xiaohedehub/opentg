// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Access and query methods for Graph.

///|
/// Returns the number of live nodes in the graph.
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// g.add_node(1)
/// g.add_node(2)
/// assert_eq!(g.node_count(), 2)
/// ```
pub fn[N, E] Graph::node_count(self : Graph[N, E]) -> Int {
  self.node_count
}

///|
/// Returns the number of live edges in the graph.
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// let a = g.add_node(1)
/// let b = g.add_node(2)
/// g.add_edge(a, b, 10)
/// assert_eq!(g.edge_count(), 1)
/// ```
pub fn[N, E] Graph::edge_count(self : Graph[N, E]) -> Int {
  self.edge_count
}

///|
/// Returns the weight of a node, or `None` if the index is invalid.
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// let a = g.add_node("hello")
/// assert_eq!(g.node_weight(a), Some("hello"))
/// ```
pub fn[N, E] Graph::node_weight(self : Graph[N, E], node : NodeIndex) -> N? {
  if node.index >= self.nodes.length() {
    return None
  }
  self.nodes[node.index]
}

///|
/// Sets the weight of a node. No-op if the node index is invalid.
pub fn[N, E] Graph::set_node_weight(
  self : Graph[N, E],
  node : NodeIndex,
  weight : N,
) -> Unit {
  if node.index < self.nodes.length() {
    self.nodes[node.index] = Some(weight)
  }
}

///|
/// Returns the weight of an edge, or `None` if the index is invalid.
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// let a = g.add_node(1)
/// let b = g.add_node(2)
/// let e = g.add_edge(a, b, 42)
/// assert_eq!(g.edge_weight(e), Some(42))
/// ```
pub fn[N, E] Graph::edge_weight(self : Graph[N, E], edge : EdgeIndex) -> E? {
  if edge.index >= self.edges.length() {
    return None
  }
  match self.edges[edge.index] {
    Some(e) => Some(e.weight)
    None => None
  }
}

///|
/// Returns the source node of an edge, or `None` if the edge is invalid.
pub fn[N, E] Graph::edge_source(
  self : Graph[N, E],
  edge : EdgeIndex,
) -> NodeIndex? {
  if edge.index >= self.edges.length() {
    return None
  }
  match self.edges[edge.index] {
    Some(e) => Some(e.source)
    None => None
  }
}

///|
/// Returns the target node of an edge, or `None` if the edge is invalid.
pub fn[N, E] Graph::edge_target(
  self : Graph[N, E],
  edge : EdgeIndex,
) -> NodeIndex? {
  if edge.index >= self.edges.length() {
    return None
  }
  match self.edges[edge.index] {
    Some(e) => Some(e.target)
    None => None
  }
}

///|
/// Finds an edge between two nodes.
///
/// If multiple parallel edges exist, returns the first one found.
/// Returns `None` if no edge connects `source` to `target`.
pub fn[N, E] Graph::find_edge(
  self : Graph[N, E],
  source : NodeIndex,
  target : NodeIndex,
) -> EdgeIndex? {
  if source.index >= self.adj.length() {
    return None
  }
  for entry in self.adj[source.index] {
    if entry.neighbor == target {
      return Some(entry.edge)
    }
  } nobreak {
    None
  }
}

///|
/// Returns `true` if `node` is a valid (live) node in the graph.
pub fn[N, E] Graph::contains_node(self : Graph[N, E], node : NodeIndex) -> Bool {
  if node.index >= self.nodes.length() {
    return false
  }
  self.nodes[node.index] is Some(_)
}

///|
/// Returns `true` if `edge` is a valid (live) edge in the graph.
pub fn[N, E] Graph::contains_edge(self : Graph[N, E], edge : EdgeIndex) -> Bool {
  if edge.index >= self.edges.length() {
    return false
  }
  self.edges[edge.index] is Some(_)
}

///|
/// Returns an iterator over the neighbors of `node` along with the
/// corresponding edge indices.
///
/// For directed graphs, this returns only outgoing neighbors.
/// For undirected graphs, this returns all incident neighbors.
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// let a = g.add_node("A")
/// let b = g.add_node("B")
/// let c = g.add_node("C")
/// g.add_edge(a, b, 1)
/// g.add_edge(a, c, 2)
/// let ns : Array[(NodeIndex, EdgeIndex)] = g.neighbors(a).collect()
/// assert_eq!(ns.length(), 2)
/// ```
pub fn[N, E] Graph::neighbors(
  self : Graph[N, E],
  node : NodeIndex,
) -> Iter[(NodeIndex, EdgeIndex)] {
  if node.index >= self.adj.length() {
    return [].iter()
  }
  self.adj[node.index].iter().map(fn(entry) { (entry.neighbor, entry.edge) })
}

///|
/// Returns an iterator over edges incident to `node`.
///
/// Each item is an `EdgeIndex`. For directed graphs, this includes
/// only outgoing edges.
pub fn[N, E] Graph::edges(
  self : Graph[N, E],
  node : NodeIndex,
) -> Iter[EdgeIndex] {
  if node.index >= self.adj.length() {
    return [].iter()
  }
  self.adj[node.index].iter().map(fn(entry) { entry.edge })
}

///|
/// Returns the out-degree (number of outgoing edges) of `node`.
pub fn[N, E] Graph::out_degree(self : Graph[N, E], node : NodeIndex) -> Int {
  if node.index >= self.adj.length() {
    return 0
  }
  self.adj[node.index].length()
}

///|
/// Returns the in-degree (number of incoming edges) of `node`.
///
/// For undirected graphs, this equals out_degree.
/// For directed graphs, this requires scanning all adjacency lists.
///
/// # Complexity: O(E) for directed graphs, O(1) for undirected
pub fn[N, E] Graph::in_degree(self : Graph[N, E], node : NodeIndex) -> Int {
  if self.ty == GraphType::Undirected {
    return self.out_degree(node)
  }
  if node.index >= self.nodes.length() {
    return 0
  }
  if self.nodes[node.index] is None {
    return 0
  }
  // Scan all edges for incoming connections
  let mut count = 0
  for i in 0..<self.edges.length() {
    match self.edges[i] {
      Some(e) => if e.target == node { count += 1 }
      None => ()
    }
  } nobreak {
    ()
  }
  count
}

///|
/// Returns an iterator over edges connecting `source` to `target`.
///
/// Includes parallel edges if present.
pub fn[N, E] Graph::edges_connecting(
  self : Graph[N, E],
  source : NodeIndex,
  target : NodeIndex,
) -> Iter[EdgeIndex] {
  if source.index >= self.adj.length() {
    return [].iter()
  }
  self.adj[source.index]
  .iter()
  .filter(fn(entry) { entry.neighbor == target })
  .map(fn(entry) { entry.edge })
}

///|
/// Returns `max_index + 1` where `max_index` is the largest `NodeIndex.index`
/// among live nodes. Returns 0 if the graph has no nodes.
///
/// Useful for sizing dense arrays indexed by `NodeIndex.index`.
pub fn[N, E] Graph::max_node_index(self : Graph[N, E]) -> Int {
  if self.node_count == 0 {
    return 0
  }
  let mut max_idx : Int = 0
  for node in self.node_indices() {
    if node.index > max_idx {
      max_idx = node.index
    }
  }
  max_idx + 1
}
