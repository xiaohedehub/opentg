// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Cycle detection for directed and undirected graphs.

///|
/// Checks if a directed graph contains any cycle.
///
/// Uses three-color DFS (white=0, gray=1, black=2).
///
/// # Complexity: O(V + E)
pub fn[N, E] is_cyclic_directed(graph : @graph.Graph[N, E]) -> Bool {
  let nodes = graph.node_indices()
  let n = nodes.length()
  if n == 0 {
    return false
  }

  let size = graph.max_node_index()
  // 0 = unvisited, 1 = in current DFS path, 2 = fully processed
  let color : Array[Int] = Array::makei(size, fn(_) { 0 })

  for node in nodes {
    if color[node.index] == 0 {
      if dfs_cycle_directed(graph, node, color) {
        return true
      }
    }
  }

  false
}

///|
fn[N, E] dfs_cycle_directed(
  graph : @graph.Graph[N, E],
  u : @graph.NodeIndex,
  color : Array[Int],
) -> Bool {
  color[u.index] = 1 // in current path

  for pair in graph.neighbors(u) {
    let (v, _edge) = pair
    if color[v.index] == 1 {
      return true // back edge -> cycle
    }
    if color[v.index] == 0 {
      if dfs_cycle_directed(graph, v, color) {
        return true
      }
    }
  }

  color[u.index] = 2 // fully processed
  false
}

///|
/// Checks if an undirected graph contains any cycle.
///
/// Uses DFS with parent tracking.
///
/// # Complexity: O(V + E)
pub fn[N, E] is_cyclic_undirected(graph : @graph.Graph[N, E]) -> Bool {
  let nodes = graph.node_indices()
  let n = nodes.length()
  if n == 0 {
    return false
  }

  let visited : @hashset.HashSet[@graph.NodeIndex] = @hashset.HashSet([])

  for node in nodes {
    if !visited.contains(node) {
      if dfs_cycle_undirected(graph, node, node, visited) {
        return true
      }
    }
  }

  false
}

///|
fn[N, E] dfs_cycle_undirected(
  graph : @graph.Graph[N, E],
  u : @graph.NodeIndex,
  parent : @graph.NodeIndex,
  visited : @hashset.HashSet[@graph.NodeIndex],
) -> Bool {
  visited.add(u)

  for pair in graph.neighbors(u) {
    let (v, _edge) = pair
    if v == u {
      return true // self-loop is a cycle
    }
    if !visited.contains(v) {
      if dfs_cycle_undirected(graph, v, u, visited) {
        return true
      }
    } else if v != parent {
      return true // back edge to a non-parent -> cycle
    }
  }

  false
}
