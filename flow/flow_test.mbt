// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

///|
/// Max flow algorithm tests: Edmonds-Karp and Dinic.

//----------------------------------------------------------------------
// Capacity callback helper
//----------------------------------------------------------------------

///|
/// Standard Int-capacity callback: extracts edge weight as capacity.
fn[N] int_capacity(graph : @graph.Graph[N, Int], e : @graph.EdgeIndex) -> Int {
  match graph.edge_weight(e) {
    Some(w) => w
    None => 0
  }
}

//----------------------------------------------------------------------
// Edmonds-Karp
//----------------------------------------------------------------------

///|
test "edmonds_karp simple path" {
  let g = @graph.Graph::new()
  let source = g.add_node(1)
  let mid = g.add_node(2)
  let sink = g.add_node(3)
  g.add_edge(source, mid, 10) |> ignore
  g.add_edge(mid, sink, 10) |> ignore

  let (flow, _flows) = @flow.edmonds_karp(g, source, sink, int_capacity)
  assert_eq(flow, 10)
}

///|
test "edmonds_karp bottleneck" {
  // Two parallel paths: one with bottleneck 7, one with bottleneck 3.
  // Max flow = 7 + 3 = 10.
  let g = @graph.Graph::new()
  let source = g.add_node(1)
  let mid1 = g.add_node(2)
  let mid2 = g.add_node(3)
  let sink = g.add_node(4)
  g.add_edge(source, mid1, 7) |> ignore
  g.add_edge(mid1, sink, 7) |> ignore
  g.add_edge(source, mid2, 3) |> ignore
  g.add_edge(mid2, sink, 3) |> ignore

  let (flow, _flows) = @flow.edmonds_karp(g, source, sink, int_capacity)
  assert_eq(flow, 10)
}

///|
test "edmonds_karp no path" {
  let g = @graph.Graph::new()
  let source = g.add_node(1)
  let sink = g.add_node(2)
  // No edge between source and sink — graph is disconnected.

  let (flow, _flows) = @flow.edmonds_karp(g, source, sink, int_capacity)
  assert_eq(flow, 0)
}

///|
test "edmonds_karp empty graph" {
  let g = @graph.Graph::new()
  // Graph has no edges — early return (0, []).
  let source = g.add_node(1)
  let sink = g.add_node(2)

  let (flow, flows) = @flow.edmonds_karp(g, source, sink, int_capacity)
  assert_eq(flow, 0)
  assert_eq(flows.length(), 0)
}

//----------------------------------------------------------------------
// Dinic
//----------------------------------------------------------------------

///|
test "dinic matches edmonds_karp" {
  // A graph with multiple paths and a cross-edge.
  //   source -> a -> sink   (capacities: 5, 10)
  //   source -> b -> sink   (capacities: 10, 5)
  // Min-cut capacity = 10, so max flow = 10.
  let g = @graph.Graph::new()
  let source = g.add_node(1)
  let a = g.add_node(2)
  let b = g.add_node(3)
  let sink = g.add_node(4)
  g.add_edge(source, a, 5) |> ignore
  g.add_edge(a, sink, 10) |> ignore
  g.add_edge(source, b, 10) |> ignore
  g.add_edge(b, sink, 5) |> ignore

  let (ek_flow, _) = @flow.edmonds_karp(g, source, sink, int_capacity)
  let (dinic_flow, _) = @flow.dinic(g, source, sink, int_capacity)

  assert_eq(ek_flow, dinic_flow)
  assert_eq(ek_flow, 10)
}
