// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Bellman-Ford single-source shortest-paths algorithm.
//
// Computes shortest distances from `source` to every reachable node in a
// graph that may contain negative edge weights.  Detects negative cycles
// reachable from the source on a final validation pass.
//
// Complexity: O(V * E)

///|
/// Run Bellman-Ford from `source`.
///
/// # Parameters
///
/// * `graph`     — the input graph (nodes of type `N`, edge data of type `E`)
/// * `source`    — the starting vertex
/// * `edge_cost` — function `(graph, edge) -> Int` returning the integer
///                 weight of a given edge; negative weights are allowed
///
/// # Returns
///
/// `Ok((dist, prev))` where:
///
/// * `dist[i]` — shortest distance from `source` to the node whose
///   `.index` is `i`, or a large sentinel value for unreachable nodes
/// * `prev[i]` — `Some(p)` where `p` is the predecessor on a shortest
///   path, or `None` for the source itself and unreachable nodes
///
/// `Err(NegativeCycle(v))` when a negative cycle is reachable from
/// `source`.  `v.index` identifies a node involved in the cycle.
pub fn[N, E] bellman_ford(
  graph : @graph.Graph[N, E],
  source : @graph.NodeIndex,
  edge_cost : (@graph.Graph[N, E], @graph.EdgeIndex) -> Int,
) -> Result[(Array[Int], Array[@graph.NodeIndex?]), @errors.NegativeCycle] {
  let nodes = graph.node_indices()
  let node_count = nodes.length()

  // Determine the largest node index so we can allocate dense arrays
  // indexed by NodeIndex.index (slots may have gaps after removals).
  let size = graph.max_node_index()

  // Large sentinel standing in for "infinity".  Chosen so that
  // sentinel + (any reasonable edge weight) does not overflow Int.
  let sentinel : Int = 0x7fffffff - 1000000

  let dist : Array[Int] = Array::makei(size, fn(_) { sentinel })
  let prev : Array[@graph.NodeIndex?] = Array::makei(size, fn(_) { None })

  // Distance from source to itself is zero.
  dist[source.index] = 0

  // ---- Relax every edge V-1 times ----
  for _ in 0..<(node_count - 1) {
    for edge in graph.edge_indices() {
      match graph.edge_source(edge) {
        Some(u) =>
          match graph.edge_target(edge) {
            Some(v) =>
              if dist[u.index] != sentinel {
                let new_dist = dist[u.index] + edge_cost(graph, edge)
                if new_dist < dist[v.index] {
                  dist[v.index] = new_dist
                  prev[v.index] = Some(u)
                }
              }
            None => ()
          }
        None => ()
      }
    }
  }

  // ---- V-th pass: detect negative cycles ----
  for edge in graph.edge_indices() {
    match graph.edge_source(edge) {
      Some(u) =>
        match graph.edge_target(edge) {
          Some(v) =>
            if dist[u.index] != sentinel {
              let new_dist = dist[u.index] + edge_cost(graph, edge)
              if new_dist < dist[v.index] {
                return Err(@errors.NegativeCycle::new(v))
              }
            }
          None => ()
        }
      None => ()
    }
  }

  Ok((dist, prev))
}
