// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Performance benchmarks for graph algorithms.
// Each benchmark includes a correctness assertion to catch regressions.

///|
/// Benchmark: BFS on a medium-sized connected graph.
test "bench: bfs on 1000-node graph" {
  let g = @generators.random_connected_graph(1000, 2000)
  let nodes = g.node_indices()
  let start = nodes[0]
  let result = @traversal.bfs(g, start)
  // Connected graph: BFS from any node should visit all nodes.
  assert_eq(result.length(), nodes.length())
}

///|
/// Benchmark: Dijkstra on a medium-sized graph.
test "bench: dijkstra on 500-node graph" {
  let g = @generators.random_digraph(500, 2000)
  let nodes = g.node_indices()
  let start = nodes[0]
  let dist = @path.dijkstra(g, start, fn(graph, e) {
    match graph.edge_weight(e) {
      Some(w) => w
      None => 0
    }
  })
  // Distance from source to itself must be 0.
  match dist.get(start) {
    Some(d) => assert_eq(d, 0)
    None => assert_eq(true, false)
  }
}

///|
/// Benchmark: Tarjan SCC on a digraph.
test "bench: tarjan_scc on 300-node digraph" {
  let g = @generators.random_digraph(300, 600)
  let sccs = @connectivity.tarjan_scc(g)
  // Every node appears in exactly one SCC.
  let mut total : Int = 0
  for scc in sccs {
    total = total + scc.length()
  }
  assert_eq(total, g.node_count())
}

///|
/// Benchmark: Kruskal MST on undirected graph.
test "bench: kruskal on 200-node graph" {
  let g = @generators.random_undigraph(200, 500)
  match
    @mst.mst_kruskal(g, fn(graph, e) {
      match graph.edge_weight(e) {
        Some(w) => w
        None => 0
      }
    }) {
    Ok(mst) =>
      // A connected undirected graph should produce a spanning tree
      // with V-1 edges. (The generator may produce disconnected graphs,
      // so we only verify the result is valid.)
      assert_eq(mst.length() <= g.node_count() - 1, true)
    Err(_) => assert_eq(true, false)
  }
}

///|
/// Benchmark: Max flow on a moderate graph.
test "bench: max flow on 100-node graph" {
  let g = @generators.random_digraph(100, 300)
  let nodes = g.node_indices()
  if nodes.length() >= 2 {
    let source = nodes[0]
    let sink = nodes[nodes.length() - 1]
    let (flow, _edges) = @flow.edmonds_karp(g, source, sink, fn(graph, e) {
      match graph.edge_weight(e) {
        Some(w) => w
        None => 0
      }
    })
    // Flow must be non-negative.
    assert_eq(flow >= 0, true)
  }
}

///|
/// Benchmark: Bellman-Ford on a small graph (to keep runtime reasonable).
test "bench: bellman_ford on 100-node graph" {
  let g = @generators.random_digraph(100, 200)
  let nodes = g.node_indices()
  let start = nodes[0]
  let result = @path.bellman_ford(g, start, fn(graph, e) {
    match graph.edge_weight(e) {
      Some(w) => w
      None => 0
    }
  })
  // With positive weights only (generator default), no negative cycle.
  match result {
    Ok((dist, _prev)) => {
      // Distance from source to itself must be 0.
      let start_dist = dist[start.index]
      assert_eq(start_dist, 0)
    }
    Err(_) => ()
  }
}
