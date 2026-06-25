// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

///|
/// Connectivity algorithm tests.

// ============================================================================
// Tarjan SCC tests
// ============================================================================

///|
test "tarjan scc simple cycle" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  g.add_edge(a, b, ()) |> ignore
  g.add_edge(b, a, ()) |> ignore
  let sccs = @connectivity.tarjan_scc(g)
  assert_eq(sccs.length(), 1)
  assert_eq(sccs[0].length(), 2)
  // Verify sum of SCC sizes equals node count
  let mut total = 0
  for scc in sccs {
    total += scc.length()
  }
  assert_eq(total, g.node_count())
}

///|
test "tarjan scc dag" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, ()) |> ignore
  g.add_edge(b, c, ()) |> ignore
  let sccs = @connectivity.tarjan_scc(g)
  assert_eq(sccs.length(), 3)
  // Each SCC should have size 1 (no cycles in a DAG)
  for scc in sccs {
    assert_eq(scc.length(), 1)
  }
  // Verify sum of SCC sizes equals node count
  let mut total = 0
  for scc in sccs {
    total += scc.length()
  }
  assert_eq(total, g.node_count())
}

// ============================================================================
// Kosaraju SCC tests
// ============================================================================

///|
test "kosaraju scc matches tarjan" {
  // Create a cycle graph: A->B, B->A
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  g.add_edge(a, b, ()) |> ignore
  g.add_edge(b, a, ()) |> ignore
  let tarjan_sccs = @connectivity.tarjan_scc(g)
  let kosaraju_sccs = @connectivity.kosaraju_scc(g)
  // Both algorithms should find one SCC of size 2
  assert_eq(kosaraju_sccs.length(), tarjan_sccs.length())
  assert_eq(kosaraju_sccs.length(), 1)
  assert_eq(kosaraju_sccs[0].length(), tarjan_sccs[0].length())
  // Verify sum of SCC sizes equals node count
  let mut total = 0
  for scc in kosaraju_sccs {
    total += scc.length()
  }
  assert_eq(total, g.node_count())
}

// ============================================================================
// Connected Components tests
// ============================================================================

///|
test "connected components undirected" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new_undirected()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  let d = g.add_node(4)
  g.add_edge(a, b, ()) |> ignore
  g.add_edge(c, d, ()) |> ignore
  let comps = @connectivity.connected_components(g)
  assert_eq(comps.length(), 2)
  // Each component should have size 2
  for comp in comps {
    assert_eq(comp.length(), 2)
  }
  // Verify sum of component sizes equals node count
  let mut total = 0
  for comp in comps {
    total += comp.length()
  }
  assert_eq(total, g.node_count())
}

///|
test "connected components single node" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new_undirected()
  g.add_node(1) |> ignore
  let comps = @connectivity.connected_components(g)
  assert_eq(comps.length(), 1)
  assert_eq(comps[0].length(), 1)
  // Verify sum of component sizes equals node count
  let mut total = 0
  for comp in comps {
    total += comp.length()
  }
  assert_eq(total, g.node_count())
}

// ============================================================================
// Bridges tests
// ============================================================================

///|
test "bridges triangle" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new_undirected()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, ()) |> ignore
  g.add_edge(b, c, ()) |> ignore
  g.add_edge(a, c, ()) |> ignore
  let bridges = @connectivity.bridges(g)
  // Triangle has no bridges: removing any single edge still leaves an
  // alternative path through the third vertex.
  let bridge_arr : Array[@graph.EdgeIndex] = bridges.iter().collect()
  assert_eq(bridge_arr.length(), 0)
}

///|
test "bridges simple path" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new_undirected()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  let e1 = g.add_edge(a, b, ())
  let e2 = g.add_edge(b, c, ())
  let bridges = @connectivity.bridges(g)
  // In a path A-B-C, both edges are bridges.
  let bridge_arr : Array[@graph.EdgeIndex] = bridges.iter().collect()
  assert_eq(bridge_arr.length(), 2)
  assert_eq(bridges.contains(e1), true)
  assert_eq(bridges.contains(e2), true)
}

// ============================================================================
// Articulation Points tests
// ============================================================================

///|
test "articulation points simple" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new_undirected()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, ()) |> ignore
  g.add_edge(b, c, ()) |> ignore
  let ap = @connectivity.articulation_points(g)
  // B is the articulation point (cut vertex) in path A-B-C.
  assert_eq(ap.contains(b), true)
  assert_eq(ap.contains(a), false)
  assert_eq(ap.contains(c), false)
  // Exactly one articulation point.
  let ap_arr : Array[@graph.NodeIndex] = ap.iter().collect()
  assert_eq(ap_arr.length(), 1)
}
