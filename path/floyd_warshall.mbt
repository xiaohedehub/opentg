// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Floyd-Warshall all-pairs shortest path algorithm.
// Computes shortest paths between every pair of nodes in O(V^3) time.
// Detects negative cycles via the diagonal of the distance matrix.

///|
/// Computes all-pairs shortest paths using the Floyd-Warshall algorithm.
///
/// Builds an n×n distance matrix (n = number of nodes), initializes it
/// with edge costs, then relaxes every pair (i, j) through every
/// intermediate node k. After the triple loop, a negative value on the
/// diagonal signals a negative cycle.
///
/// # Type Parameters
///
/// * `N` — node payload type
/// * `E` — edge payload type
///
/// # Parameters
///
/// * `graph` — the input graph. Works with both directed and undirected
///   graphs.
/// * `edge_cost` — a function that receives the graph and an edge index
///   and returns the integer cost of traversing that edge. Negative
///   weights are allowed.
///
/// # Returns
///
/// * `Ok(dist)` — a `HashMap` from `(source, target)` node pairs to the
///   shortest-path distance. Only pairs with a finite path are included;
///   unreachable pairs are absent from the map. Self-pairs (i, i) are
///   omitted.
/// * `Err(NegativeCycle)` — a negative-weight cycle exists in the graph.
///
/// # Complexity
///
/// * **Time:** O(V³) — the triple nested loop dominates.
/// * **Space:** O(V²) — the distance matrix plus the result HashMap.
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// let a = g.add_node("A")
/// let b = g.add_node("B")
/// let c = g.add_node("C")
/// g.add_edge(a, b, 1)
/// g.add_edge(b, c, 2)
/// g.add_edge(a, c, 5)
///
/// let result = @path.floyd_warshall(g, fn(graph, e) {
///   match graph.edge_weight(e) {
///     Some(w) => w
///     None => 0
///   }
/// })
/// match result {
///   Ok(dist) => {
///     match dist.get((a, c)) {
///       Some(d) => assert_eq!(d, 3)
///       None => @test.fail()
///     }
///   }
///   Err(_) => @test.fail()
/// }
/// ```
pub fn[N, E] floyd_warshall(
  graph : @graph.Graph[N, E],
  edge_cost : (@graph.Graph[N, E], @graph.EdgeIndex) -> Int,
) -> Result[
  @hashmap.HashMap[(@graph.NodeIndex, @graph.NodeIndex), Int],
  @errors.NegativeCycle,
] {
  // Collect every live node and assign it a dense 0..n-1 index.
  let nodes = graph.node_indices()
  let n = nodes.length()

  let idx_map : @hashmap.HashMap[@graph.NodeIndex, Int] = @hashmap.HashMap([])
  for i in 0..<n {
    idx_map.set(nodes[i], i)
  }

  // Sentinel for "unreachable".  Large enough that adding two real edge
  // weights never overflows a 32-bit signed Int.  Adding two sentinels
  // is guarded by the `!= sentinel` checks in the relaxation loops.
  let sentinel = 2147483647

  // n×n distance matrix, initialized to sentinel.
  let dist : Array[Array[Int]] = Array::makei(n, fn(_) {
    Array::makei(n, fn(_) { sentinel })
  })

  // Distance from a node to itself is zero.
  for i in 0..<n {
    dist[i][i] = 0
  }

  // Populate initial distances from every edge.
  for edge in graph.edge_indices() {
    let src = graph.edge_source(edge)
    let tgt = graph.edge_target(edge)
    match (src, tgt) {
      (Some(s), Some(t)) =>
        match (idx_map.get(s), idx_map.get(t)) {
          (Some(u), Some(v)) => {
            let cost = edge_cost(graph, edge)
            if cost < dist[u][v] {
              dist[u][v] = cost
            }
            // Undirected graphs: the edge can be traversed both ways.
            if graph.is_undirected() {
              if cost < dist[v][u] {
                dist[v][u] = cost
              }
            }
          }
          _ => ()
        }
      _ => ()
    }
  }

  // Floyd-Warshall relaxation: for every pair (i, j), try going
  // through every possible intermediate node k.
  for k in 0..<n {
    for i in 0..<n {
      if dist[i][k] != sentinel {
        for j in 0..<n {
          if dist[k][j] != sentinel {
            let through_k = dist[i][k] + dist[k][j]
            if through_k < dist[i][j] {
              dist[i][j] = through_k
            }
          }
        }
      }
    }
  }

  // Negative-cycle detection: a negative diagonal entry means there is
  // a path from a node back to itself with negative total weight.
  for i in 0..<n {
    if dist[i][i] < 0 {
      return Err(@errors.NegativeCycle::new(nodes[i]))
    }
  }

  // Convert the matrix back to a HashMap keyed by (source, target) pairs.
  // Self-pairs and unreachable pairs are omitted.
  let result : @hashmap.HashMap[(@graph.NodeIndex, @graph.NodeIndex), Int] = @hashmap.HashMap([],
  )
  for i in 0..<n {
    let src = nodes[i]
    for j in 0..<n {
      if i != j && dist[i][j] != sentinel {
        result.set((src, nodes[j]), dist[i][j])
      }
    }
  }

  Ok(result)
}
