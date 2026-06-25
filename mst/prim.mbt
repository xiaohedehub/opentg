// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Prim's Minimum Spanning Tree algorithm.
//
// Complexity: O((V + E) log V)

///|
/// Internal state stored in the priority queue.
///
/// Ordered by `weight` so that the min-heap pops the lightest edge first.
struct PrimState {
  node : @graph.NodeIndex
  edge : @graph.EdgeIndex
  weight : Int
} derive(Eq)

///|
/// Natural ordering by edge weight so the min-heap pops the lightest edge first.
impl Compare for PrimState with fn compare(self, other) {
  self.weight.compare(other.weight)
}

///|
/// Compute a Minimum Spanning Tree using Prim's algorithm.
///
/// Starting from `root`, the algorithm grows the MST one edge at a time by
/// repeatedly adding the minimum-weight edge that connects a visited node
/// to an unvisited node. A priority queue selects the next edge, and a
/// hash set tracks which nodes have already been incorporated into the tree.
///
/// # Requirements
///
/// The graph **must** be undirected. Passing a directed graph returns
/// `Err(DirectedGraphNotSupported)`.
///
/// # Parameters
///
/// * `graph` — the input graph (must be undirected)
/// * `root` — the starting node from which the MST grows
/// * `edge_weight` — a function `(graph, edge) -> Int` returning the integer
///   weight of a given edge. Smaller values are preferred by the algorithm.
///
/// # Returns
///
/// * `Ok(edges)` — array of `EdgeIndex` values forming the MST for the
///   connected component containing `root`. Empty for 0 or 1 nodes.
///   For disconnected graphs, only one tree is returned.
/// * `Err(DirectedGraphNotSupported)` — the graph is directed.
///
/// # Complexity
///
/// * **Time:**  O((V + E) log V) — each edge may be pushed onto the
///   priority queue once, and each push/pop costs O(log V).
/// * **Space:** O(V) — the visited set and priority queue hold at most V
///   fresh entries at a time (stale entries in the PQ may temporarily
///   increase its size).
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new_undirected()
/// let a = g.add_node("A")
/// let b = g.add_node("B")
/// let c = g.add_node("C")
/// g.add_edge(a, b, 5)
/// g.add_edge(b, c, 3)
/// g.add_edge(a, c, 10)
///
/// match @mst.mst_prim(g, a, fn(graph, e) {
///   match graph.edge_weight(e) {
///     Some(w) => w
///     None => 0
///   }
/// }) {
///   Ok(mst) => {
///     // MST should contain b-c (weight 3) and a-b (weight 5)
///     assert_eq!(mst.length(), 2)
///   }
///   Err(_) => @test.fail()
/// }
/// ```
pub fn[N, E] mst_prim(
  graph : @graph.Graph[N, E],
  root : @graph.NodeIndex,
  edge_weight : (@graph.Graph[N, E], @graph.EdgeIndex) -> Int,
) -> Result[Array[@graph.EdgeIndex], @errors.DirectedGraphNotSupported] {
  // Undirected graphs only — directed edges break the MST contract.
  if graph.is_directed() {
    return Err(@errors.DirectedGraphNotSupported::new())
  }

  // Trivial cases: empty or single-node graph has no edges in the MST.
  let n = graph.node_count()
  if n <= 1 {
    return Ok([])
  }

  let visited : @hashset.HashSet[@graph.NodeIndex] = @hashset.HashSet([])
  let mst_edges : Array[@graph.EdgeIndex] = []
  let pq : @priority_queue.PriorityQueue[PrimState] = @priority_queue.PriorityQueue([],
  )

  // Mark the root as visited and enqueue all incident edges.
  visited.add(root)

  for pair in graph.neighbors(root) {
    let w = edge_weight(graph, pair.1)
    pq.push(PrimState::{ node: pair.0, edge: pair.1, weight: w })
  }

  // Greedily expand the MST with the lightest edge to an unvisited node.
  while pq.length() > 0 {
    match pq.pop() {
      Some(state) => {
        // Skip stale entries — this node may have been visited via a
        // lighter edge that was popped earlier.
        if visited.contains(state.node) {
          continue
        }

        visited.add(state.node)
        mst_edges.push(state.edge)

        // Enqueue all edges from the newly visited node.
        for pair in graph.neighbors(state.node) {
          if !visited.contains(pair.0) {
            let w = edge_weight(graph, pair.1)
            pq.push(PrimState::{ node: pair.0, edge: pair.1, weight: w })
          }
        }
      }
      None => break
    }
  }

  Ok(mst_edges)
}
