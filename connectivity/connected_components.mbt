// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Connected components for undirected graphs (weakly for directed).

///|
/// Finds connected components.
///
/// For undirected graphs, finds standard connected components.
/// For directed graphs, finds weakly connected components
/// by treating all edges as undirected.
///
/// # Complexity
///
/// Time: O(V + E), Space: O(V + E)
pub fn[N, E] connected_components(
  graph : @graph.Graph[N, E],
) -> Array[Array[@graph.NodeIndex]] {
  let nodes = graph.node_indices()
  let visited : @hashset.HashSet[@graph.NodeIndex] = @hashset.HashSet([])
  let result : Array[Array[@graph.NodeIndex]] = []

  // Build undirected adjacency so we can traverse in both directions.
  // For directed graphs this ensures weakly-connected semantics;
  // for undirected graphs it mirrors the existing bidirectional adjacency.
  let adj = build_undirected_adj(graph)

  for node in nodes {
    if !visited.contains(node) {
      let comp : Array[@graph.NodeIndex] = []
      bfs_collect(adj, node, visited, comp)
      result.push(comp)
    }
  }

  result
}

///|
/// Build an undirected adjacency list from all live edges.
/// Each edge contributes both s→t and t→s entries.
fn[N, E] build_undirected_adj(
  graph : @graph.Graph[N, E],
) -> Array[Array[@graph.NodeIndex]] {
  // Determine the number of slots needed (max node index + 1).
  let adj : Array[Array[@graph.NodeIndex]] = Array::makei(
    graph.max_node_index(),
    fn(_) { [] },
  )
  for edge in graph.edge_indices() {
    match (graph.edge_source(edge), graph.edge_target(edge)) {
      (Some(s), Some(t)) => {
        adj[s.index].push(t)
        adj[t.index].push(s)
      }
      _ => ()
    }
  }
  adj
}

///|
/// BFS from `start` using the pre-built undirected adjacency,
/// appending every reachable node to `comp`.
fn bfs_collect(
  adj : Array[Array[@graph.NodeIndex]],
  start : @graph.NodeIndex,
  visited : @hashset.HashSet[@graph.NodeIndex],
  comp : Array[@graph.NodeIndex],
) -> Unit {
  let queue : @deque.Deque[@graph.NodeIndex] = @deque.Deque([])
  queue.push_back(start)
  visited.add(start)

  while !queue.is_empty() {
    match queue.pop_front() {
      Some(node) => {
        comp.push(node)
        if node.index < adj.length() {
          for neighbor in adj[node.index] {
            if !visited.contains(neighbor) {
              visited.add(neighbor)
              queue.push_back(neighbor)
            }
          }
        }
      }
      None => ()
    }
  }
}
