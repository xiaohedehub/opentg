// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Random graph generators for property-based testing.

///|
/// Creates a random directed graph with `n` nodes and approximately `e` edges.
///
/// Node weights are sequential integers. Edge weights are random in [1, 100).
/// Self-loops are avoided.
pub fn random_digraph(n : Int, e : Int) -> @graph.Graph[Int, Int] {
  let g = @graph.Graph::with_directed_capacity(n, e)
  for i in 0..<n {
    g.add_node(i) |> ignore
  }
  let nodes = g.node_indices()
  let mut added = 0
  // Simple random edge generation using linear congruential method
  let mut seed : Int = 12345
  while added < e {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff
    let u = nodes[seed % n]
    seed = (seed * 1103515245 + 12345) & 0x7fffffff
    let v = nodes[seed % n]
    if u != v {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff
      let w = seed % 99 + 1
      g.add_edge(u, v, w) |> ignore
      added = added + 1
    }
  }
  g
}

///|
/// Creates a random undirected graph with `n` nodes and approximately `e` edges.
pub fn random_undigraph(n : Int, e : Int) -> @graph.Graph[Int, Int] {
  let g = @graph.Graph::with_undirected_capacity(n, e)
  for i in 0..<n {
    g.add_node(i) |> ignore
  }
  let nodes = g.node_indices()
  let mut added = 0
  let mut seed : Int = 67890
  while added < e {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff
    let u = nodes[seed % n]
    seed = (seed * 1103515245 + 12345) & 0x7fffffff
    let v = nodes[seed % n]
    if u != v {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff
      let w = seed % 99 + 1
      g.add_edge(u, v, w) |> ignore
      added = added + 1
    }
  }
  g
}

///|
/// Creates a random connected undirected graph by first building a spanning
/// tree (via random edges) and then adding extra edges.
pub fn random_connected_graph(
  n : Int,
  extra_edges : Int,
) -> @graph.Graph[Int, Int] {
  let g = @graph.Graph::new_undirected()
  for i in 0..<n {
    g.add_node(i) |> ignore
  }
  let nodes = g.node_indices()
  // Build a spanning tree
  for i in 1..<n {
    g.add_edge(nodes[i - 1], nodes[i], 1) |> ignore
  }
  // Add extra random edges
  let mut seed : Int = 34567
  let mut added = 0
  while added < extra_edges {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff
    let u = nodes[seed % n]
    seed = (seed * 1103515245 + 12345) & 0x7fffffff
    let v = nodes[seed % n]
    if u != v {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff
      let w = seed % 99 + 1
      let existing = g.find_edge(u, v)
      match existing {
        Some(_) => ()
        None => {
          g.add_edge(u, v, w) |> ignore
          added = added + 1
        }
      }
    }
  }
  g
}

///|
/// Creates a complete graph on `n` nodes (undirected).
pub fn complete_graph(n : Int) -> @graph.Graph[Int, Int] {
  let g = @graph.Graph::new_undirected()
  for i in 0..<n {
    g.add_node(i) |> ignore
  }
  let nodes = g.node_indices()
  for i in 0..<n {
    for j in (i + 1)..<n {
      g.add_edge(nodes[i], nodes[j], 1) |> ignore
    }
  }
  g
}

///|
/// Creates a DAG (directed acyclic graph) with `n` nodes and `e` edges.
///
/// Nodes are topologically ordered by index, so edges only go from
/// lower-indexed to higher-indexed nodes.
pub fn random_dag(n : Int, e : Int) -> @graph.Graph[Int, Int] {
  let g = @graph.Graph::new()
  for i in 0..<n {
    g.add_node(i) |> ignore
  }
  let nodes = g.node_indices()
  let max_edges = n * (n - 1) / 2
  let target = if e > max_edges { max_edges } else { e }
  let mut seed : Int = 98765
  let mut added = 0
  while added < target {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff
    let u_idx = seed % (n - 1)
    seed = (seed * 1103515245 + 12345) & 0x7fffffff
    let v_idx = u_idx + 1 + seed % (n - u_idx - 1)
    seed = (seed * 1103515245 + 12345) & 0x7fffffff
    let w = seed % 99 + 1
    g.add_edge(nodes[u_idx], nodes[v_idx], w) |> ignore
    added = added + 1
  }
  g
}
