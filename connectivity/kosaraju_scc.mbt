// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Kosaraju's SCC algorithm. Complexity: O(V + E)

///|
/// Finds strongly connected components using Kosaraju's two-pass algorithm.
///
/// Phase 1: DFS on the original graph to obtain finish order (postorder).
/// Phase 2: Build a reversed adjacency representation by swapping source/target
///          for every edge.
/// Phase 3: DFS on the reversed graph in reverse finish order, collecting each
///          component as it is discovered.
///
/// # Complexity
///
/// Time: O(V + E), Space: O(V + E)
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// let a = g.add_node("A")
/// let b = g.add_node("B")
/// let c = g.add_node("C")
/// g.add_edge(a, b, ())
/// g.add_edge(b, c, ())
/// g.add_edge(c, a, ())
/// let sccs = @connectivity.kosaraju_scc(g)
/// // sccs contains one component: [a, b, c] (order may vary)
/// ```
pub fn[N, E] kosaraju_scc(
  graph : @graph.Graph[N, E],
) -> Array[Array[@graph.NodeIndex]] {
  let nodes = graph.node_indices()
  let n = nodes.length()
  if n == 0 {
    return []
  }

  //------------------------------------------------------------------
  // Phase 1: DFS on the original graph to get finish order (postorder)
  //------------------------------------------------------------------
  let finish_order : Array[@graph.NodeIndex] = []
  let visited1 : @hashset.HashSet[@graph.NodeIndex] = @hashset.HashSet([])

  for node in nodes {
    if !visited1.contains(node) {
      dfs_order(graph, node, visited1, finish_order)
    }
  }

  //------------------------------------------------------------------
  // Phase 2: Build reversed adjacency
  //
  // For each edge (s -> t) in the original graph, add an entry
  // (t -> s) in the reversed adjacency so that a forward DFS on the
  // reversed graph corresponds to following incoming edges of the
  // original graph.
  //------------------------------------------------------------------

  // Determine maximum node index so we can allocate a flat array.
  let rev_adj : Array[Array[@graph.NodeIndex]] = Array::makei(
    graph.max_node_index(),
    fn(_) { [] },
  )

  for edge in graph.edge_indices() {
    match (graph.edge_source(edge), graph.edge_target(edge)) {
      (Some(s), Some(t)) => rev_adj[t.index].push(s)
      _ => ()
    }
  }

  //------------------------------------------------------------------
  // Phase 3: DFS on the reversed graph in reverse finish order
  //------------------------------------------------------------------
  let visited2 : @hashset.HashSet[@graph.NodeIndex] = @hashset.HashSet([])
  let result : Array[Array[@graph.NodeIndex]] = []

  let mut i = finish_order.length()
  while i > 0 {
    i = i - 1
    let node = finish_order[i]
    if !visited2.contains(node) {
      let comp : Array[@graph.NodeIndex] = []
      dfs_rev(rev_adj, node, visited2, comp)
      result.push(comp)
    }
  }

  result
}

//----------------------------------------------------------------------
// Internal helpers
//----------------------------------------------------------------------

///|
/// Recursive DFS that pushes each node onto `order` after all its
/// descendants have been processed (postorder / finish time).
fn[N, E] dfs_order(
  graph : @graph.Graph[N, E],
  node : @graph.NodeIndex,
  visited : @hashset.HashSet[@graph.NodeIndex],
  order : Array[@graph.NodeIndex],
) -> Unit {
  visited.add(node)
  for pair in graph.neighbors(node) {
    let (neighbor, _edge) = pair
    if !visited.contains(neighbor) {
      dfs_order(graph, neighbor, visited, order)
    }
  }
  order.push(node)
}

///|
/// Recursive DFS on the reversed adjacency, collecting every
/// reachable node into `comp`.
fn dfs_rev(
  rev_adj : Array[Array[@graph.NodeIndex]],
  node : @graph.NodeIndex,
  visited : @hashset.HashSet[@graph.NodeIndex],
  comp : Array[@graph.NodeIndex],
) -> Unit {
  visited.add(node)
  comp.push(node)
  for neighbor in rev_adj[node.index] {
    if !visited.contains(neighbor) {
      dfs_rev(rev_adj, neighbor, visited, comp)
    }
  }
}
