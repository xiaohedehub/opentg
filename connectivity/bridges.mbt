// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Bridge and articulation point finding (Tarjan's algorithm).
// Complexity: O(V + E)

///|
/// Finds all bridges in an undirected graph.
///
/// A bridge is an edge whose removal disconnects the graph.
/// Returns an empty set for directed graphs.
///
/// # Complexity
///
/// Time: O(V + E), Space: O(V)
pub fn[N, E] bridges(
  graph : @graph.Graph[N, E],
) -> @hashset.HashSet[@graph.EdgeIndex] {
  let result : @hashset.HashSet[@graph.EdgeIndex] = @hashset.HashSet([])

  // Only makes sense for undirected graphs
  if graph.is_directed() {
    return result
  }

  let nodes = graph.node_indices()
  let n = nodes.length()
  if n == 0 {
    return result
  }

  let size = graph.max_node_index()
  let visited : Array[Bool] = Array::makei(size, fn(_) { false })
  let disc : Array[Int] = Array::makei(size, fn(_) { -1 })
  let low : Array[Int] = Array::makei(size, fn(_) { -1 })
  let mut time : Int = 0

  for node in nodes {
    if !visited[node.index] {
      time = bridge_dfs(graph, node, node, visited, disc, low, time, result)
    }
  }

  result
}

///|
/// Recursive DFS for bridge finding with parent tracking.
///
/// `parent` is set to `u` itself for the DFS root so that
/// `v != parent` correctly excludes only the tree-edge parent.
fn[N, E] bridge_dfs(
  graph : @graph.Graph[N, E],
  u : @graph.NodeIndex,
  parent : @graph.NodeIndex,
  visited : Array[Bool],
  disc : Array[Int],
  low : Array[Int],
  time : Int,
  result : @hashset.HashSet[@graph.EdgeIndex],
) -> Int {
  visited[u.index] = true
  let mut cur_time = time + 1
  disc[u.index] = cur_time
  low[u.index] = cur_time

  for pair in graph.neighbors(u) {
    let (v, edge) = pair
    if !visited[v.index] {
      cur_time = bridge_dfs(graph, v, u, visited, disc, low, cur_time, result)
      if low[v.index] < low[u.index] {
        low[u.index] = low[v.index]
      }
      if low[v.index] > disc[u.index] {
        result.add(edge)
      }
    } else if v != parent {
      if disc[v.index] < low[u.index] {
        low[u.index] = disc[v.index]
      }
    }
  }

  cur_time
}

///|
/// Finds all articulation points (cut vertices) in an undirected graph.
///
/// An articulation point is a node whose removal disconnects the graph.
/// Returns an empty set for directed graphs.
///
/// # Complexity
///
/// Time: O(V + E), Space: O(V)
pub fn[N, E] articulation_points(
  graph : @graph.Graph[N, E],
) -> @hashset.HashSet[@graph.NodeIndex] {
  let result : @hashset.HashSet[@graph.NodeIndex] = @hashset.HashSet([])

  if graph.is_directed() {
    return result
  }

  let nodes = graph.node_indices()
  let n = nodes.length()
  if n == 0 {
    return result
  }

  let size = graph.max_node_index()
  let visited : Array[Bool] = Array::makei(size, fn(_) { false })
  let disc : Array[Int] = Array::makei(size, fn(_) { -1 })
  let low : Array[Int] = Array::makei(size, fn(_) { -1 })
  let mut time : Int = 0

  for node in nodes {
    if !visited[node.index] {
      time = ap_dfs(graph, node, node, visited, disc, low, time, result)
    }
  }

  result
}

///|
/// Recursive DFS for articulation point finding with parent tracking.
///
/// `parent` is set to `u` itself for the DFS root; thus `u == parent`
/// identifies the root.  A root is an articulation point iff it has
/// more than one child in the DFS tree.  A non-root node is an
/// articulation point iff it has a child `v` with `low[v] >= disc[u]`.
fn[N, E] ap_dfs(
  graph : @graph.Graph[N, E],
  u : @graph.NodeIndex,
  parent : @graph.NodeIndex,
  visited : Array[Bool],
  disc : Array[Int],
  low : Array[Int],
  time : Int,
  result : @hashset.HashSet[@graph.NodeIndex],
) -> Int {
  visited[u.index] = true
  let mut cur_time = time + 1
  disc[u.index] = cur_time
  low[u.index] = cur_time
  let mut children : Int = 0
  let is_root = u == parent

  for pair in graph.neighbors(u) {
    let (v, _edge) = pair
    if !visited[v.index] {
      children += 1
      cur_time = ap_dfs(graph, v, u, visited, disc, low, cur_time, result)
      if low[v.index] < low[u.index] {
        low[u.index] = low[v.index]
      }
      if !is_root && low[v.index] >= disc[u.index] {
        result.add(u)
      }
    } else if v != parent {
      if disc[v.index] < low[u.index] {
        low[u.index] = disc[v.index]
      }
    }
  }

  if is_root && children > 1 {
    result.add(u)
  }

  cur_time
}
