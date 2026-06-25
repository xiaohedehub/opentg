// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Construction and mutation methods for Graph.

///|
/// Creates a new empty directed graph.
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// assert_eq!(g.node_count(), 0)
/// assert_eq!(g.edge_count(), 0)
/// assert_eq!(g.is_directed(), true)
/// ```
pub fn[N, E] Graph::new() -> Graph[N, E] {
  Graph::with_capacity(0, 0, GraphType::Directed)
}

///|
/// Creates a new empty undirected graph.
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new_undirected()
/// assert_eq!(g.is_directed(), false)
/// ```
pub fn[N, E] Graph::new_undirected() -> Graph[N, E] {
  Graph::with_capacity(0, 0, GraphType::Undirected)
}

///|
/// Creates a new directed graph with pre-allocated capacity.
pub fn[N, E] Graph::with_directed_capacity(
  nodes_cap : Int,
  edges_cap : Int,
) -> Graph[N, E] {
  Graph::with_capacity(nodes_cap, edges_cap, GraphType::Directed)
}

///|
/// Creates a new undirected graph with pre-allocated capacity.
pub fn[N, E] Graph::with_undirected_capacity(
  nodes_cap : Int,
  edges_cap : Int,
) -> Graph[N, E] {
  Graph::with_capacity(nodes_cap, edges_cap, GraphType::Undirected)
}

///|
/// Internal: common constructor.
fn[N, E] Graph::with_capacity(
  nodes_cap : Int,
  edges_cap : Int,
  ty : GraphType,
) -> Graph[N, E] {
  let ncap = if nodes_cap < 4 { 4 } else { nodes_cap }
  let ecap = if edges_cap < 4 { 4 } else { edges_cap }
  {
    nodes: Array::makei(ncap, fn(_) { None }),
    edges: Array::makei(ecap, fn(_) { None }),
    adj: Array::makei(ncap, fn(_) { [] }),
    node_count: 0,
    edge_count: 0,
    next_node_idx: 0,
    next_edge_idx: 0,
    free_nodes: [],
    free_edges: [],
    ty,
  }
}

//----------------------------------------------------------------------
// Internal helpers: grow arrays when needed
//----------------------------------------------------------------------

///|
fn[N, E] Graph::grow_nodes_if_needed(self : Graph[N, E], idx : Int) -> Unit {
  if idx >= self.nodes.length() {
    let new_len = (idx + 1) * 2
    let new_nodes : Array[N?] = Array::makei(new_len, fn(_) { None })
    for i in 0..<self.nodes.length() {
      new_nodes[i] = self.nodes[i]
    }
    self.nodes = new_nodes
    let new_adj : Array[Array[AdjEntry]] = Array::makei(new_len, fn(_) { [] })
    for i in 0..<self.adj.length() {
      new_adj[i] = self.adj[i]
    }
    self.adj = new_adj
  }
}

///|
fn[N, E] Graph::grow_edges_if_needed(self : Graph[N, E], idx : Int) -> Unit {
  if idx >= self.edges.length() {
    let new_len = (idx + 1) * 2
    let new_edges : Array[Edge[E]?] = Array::makei(new_len, fn(_) { None })
    for i in 0..<self.edges.length() {
      new_edges[i] = self.edges[i]
    }
    self.edges = new_edges
  }
}

//----------------------------------------------------------------------
// Node operations
//----------------------------------------------------------------------

///|
/// Adds a node with the given weight. Returns its NodeIndex.
///
/// The index remains valid until the node is removed.
///
/// # Complexity: O(1) amortized
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// let a = g.add_node("A")
/// let b = g.add_node("B")
/// assert_eq!(a.index, 0)
/// assert_eq!(b.index, 1)
/// assert_eq!(g.node_count(), 2)
/// ```
pub fn[N, E] Graph::add_node(self : Graph[N, E], weight : N) -> NodeIndex {
  let idx = match self.free_nodes.pop() {
    Some(ni) => ni.index
    None => {
      let i = self.next_node_idx
      self.next_node_idx = i + 1
      i
    }
  }
  self.grow_nodes_if_needed(idx)
  self.nodes[idx] = Some(weight)
  self.node_count += 1
  NodeIndex::{ index: idx }
}

///|
/// Removes a node and all its incident edges.
///
/// Returns the node's weight, or `None` if the node was already removed.
///
/// # Warning
///
/// After removal, the NodeIndex slot may be reused by a future `add_node`.
/// Previously stored NodeIndex values become dangling.
///
/// # Complexity: O(degree + E) for reverse-adjacency cleanup
pub fn[N, E] Graph::remove_node(self : Graph[N, E], node : NodeIndex) -> N? {
  if node.index >= self.nodes.length() {
    return None
  }
  let weight = self.nodes[node.index]
  guard weight is Some(_) else { return None }
  // Collect all edges incident to this node: outgoing from adjacency
  // list, plus incoming edges (for directed graphs) found by scanning.
  let to_remove : Array[EdgeIndex] = []
  for entry in self.adj[node.index] {
    to_remove.push(entry.edge)
  }
  // For directed graphs, also find incoming edges whose target is this node.
  if self.ty == GraphType::Directed {
    for i in 0..<self.edges.length() {
      match self.edges[i] {
        Some(e) =>
          if e.target == node {
            to_remove.push(EdgeIndex::{ index: i })
          }
        None => ()
      }
    }
  }
  for edge in to_remove {
    self.remove_edge_internal(edge) |> ignore
  }
  self.nodes[node.index] = None
  self.adj[node.index] = []
  self.node_count -= 1
  self.free_nodes.push(node)
  weight
}

//----------------------------------------------------------------------
// Edge operations
//----------------------------------------------------------------------

///|
/// Adds an edge between `source` and `target` with the given weight.
///
/// Parallel edges (multiple edges between the same pair) are allowed.
/// For undirected graphs, the edge is added in both directions.
///
/// # Complexity: O(1) amortized
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// let a = g.add_node(1)
/// let b = g.add_node(2)
/// let e = g.add_edge(a, b, 10)
/// assert_eq!(g.edge_count(), 1)
/// ```
pub fn[N, E] Graph::add_edge(
  self : Graph[N, E],
  source : NodeIndex,
  target : NodeIndex,
  weight : E,
) -> EdgeIndex {
  let idx = match self.free_edges.pop() {
    Some(ei) => ei.index
    None => {
      let i = self.next_edge_idx
      self.next_edge_idx = i + 1
      i
    }
  }
  self.grow_edges_if_needed(idx)
  self.edges[idx] = Some(Edge::{ source, target, weight })
  self.edge_count += 1
  let edge_idx = EdgeIndex::{ index: idx }
  self.grow_nodes_if_needed(source.index)
  self.grow_nodes_if_needed(target.index)
  self.adj[source.index].push(AdjEntry::{ edge: edge_idx, neighbor: target })
  if self.ty == GraphType::Undirected {
    self.adj[target.index].push(AdjEntry::{ edge: edge_idx, neighbor: source })
  }
  edge_idx
}

///|
/// Removes an edge. Returns the edge's weight, or `None` if already removed.
///
/// # Complexity: O(degree)
pub fn[N, E] Graph::remove_edge(self : Graph[N, E], edge : EdgeIndex) -> E? {
  self.remove_edge_internal(edge)
}

///|
/// Internal edge removal.
fn[N, E] Graph::remove_edge_internal(
  self : Graph[N, E],
  edge : EdgeIndex,
) -> E? {
  if edge.index >= self.edges.length() {
    return None
  }
  let stored = self.edges[edge.index]
  guard stored is Some(e) else { return None }
  // Remove from source adjacency (swap-remove for O(1) amortized).
  let src_adj = self.adj[e.source.index]
  let mut src_idx = 0
  let mut src_found = false
  while src_idx < src_adj.length() {
    if src_adj[src_idx].edge == edge {
      src_found = true
      break
    }
    src_idx = src_idx + 1
  }
  if src_found {
    let last = src_adj.length() - 1
    src_adj[src_idx] = src_adj[last]
    src_adj.pop() |> ignore
  }
  // For undirected, also remove from target adjacency.
  if self.ty == GraphType::Undirected {
    let tgt_adj = self.adj[e.target.index]
    let mut tgt_idx = 0
    let mut tgt_found = false
    while tgt_idx < tgt_adj.length() {
      if tgt_adj[tgt_idx].edge == edge {
        tgt_found = true
        break
      }
      tgt_idx = tgt_idx + 1
    }
    if tgt_found {
      let last = tgt_adj.length() - 1
      tgt_adj[tgt_idx] = tgt_adj[last]
      tgt_adj.pop() |> ignore
    }
  }
  self.edges[edge.index] = None
  self.edge_count -= 1
  self.free_edges.push(edge)
  Some(e.weight)
}

///|
/// Removes all nodes and edges from the graph.
///
/// Capacity is retained for reuse.
pub fn[N, E] Graph::clear(self : Graph[N, E]) -> Unit {
  let n = self.nodes.length()
  for i in 0..<n {
    self.nodes[i] = None
    self.adj[i] = []
  }
  let e = self.edges.length()
  for i in 0..<e {
    self.edges[i] = None
  }
  self.node_count = 0
  self.edge_count = 0
  self.next_node_idx = 0
  self.next_edge_idx = 0
  self.free_nodes = []
  self.free_edges = []
}

//----------------------------------------------------------------------
// Type query
//----------------------------------------------------------------------

///|
/// Returns `true` if the graph is directed.
pub fn[N, E] Graph::is_directed(self : Graph[N, E]) -> Bool {
  self.ty == GraphType::Directed
}

///|
/// Returns `true` if the graph is undirected.
pub fn[N, E] Graph::is_undirected(self : Graph[N, E]) -> Bool {
  self.ty == GraphType::Undirected
}
