// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

///|
/// Graph construction and access tests.

//----------------------------------------------------------------------
// Construction
//----------------------------------------------------------------------

test "create directed graph" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  assert_eq(g.node_count(), 0)
  assert_eq(g.edge_count(), 0)
  assert_eq(g.is_directed(), true)
}

///|
test "create undirected graph" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new_undirected()
  assert_eq(g.node_count(), 0)
  assert_eq(g.edge_count(), 0)
  assert_eq(g.is_undirected(), true)
}

///|
test "add_node increments count" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  g.add_node(1) |> ignore
  g.add_node(2) |> ignore
  g.add_node(3) |> ignore
  assert_eq(g.node_count(), 3)
}

///|
test "add_node with string payloads" {
  let g : @graph.Graph[String, Int] = @graph.Graph::new()
  let a = g.add_node("hello")
  let b = g.add_node("world")
  match g.node_weight(a) {
  Some(x) => assert_eq(x, "hello")
  None => assert_eq(true, false)
}
  match g.node_weight(b) {
  Some(x) => assert_eq(x, "world")
  None => assert_eq(true, false)
}
}

///|
test "add_node with int payloads" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(42)
  let b = g.add_node(99)
  match g.node_weight(a) {
  Some(x) => assert_eq(x, 42)
  None => assert_eq(true, false)
}
  match g.node_weight(b) {
  Some(x) => assert_eq(x, 99)
  None => assert_eq(true, false)
}
}

///|
test "add_edge basic" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let e = g.add_edge(a, b, 10)
  assert_eq(g.edge_count(), 1)
  match g.edge_weight(e) {
  Some(x) => assert_eq(x, 10)
  None => assert_eq(true, false)
}
}

///|
test "add_edge undirected bidirectional" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new_undirected()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let e = g.add_edge(a, b, 5)
  // Edge should be reachable from both sides.
  match (g.edge_source(e), g.edge_target(e)) {
    (Some(src), Some(tgt)) => {
      assert_eq(src.index, a.index)
      assert_eq(tgt.index, b.index)
    }
    _ => assert_eq(true, false)
  }
  let a_neighbors : Array[(@graph.NodeIndex, @graph.EdgeIndex)] = g
    .neighbors(a)
    .collect()
  assert_eq(a_neighbors.length(), 1)
  let b_neighbors : Array[(@graph.NodeIndex, @graph.EdgeIndex)] = g
    .neighbors(b)
    .collect()
  assert_eq(b_neighbors.length(), 1)
}

//----------------------------------------------------------------------
// Node / edge removal
//----------------------------------------------------------------------

///|
test "remove_node cascades edge removal" {
  let g : @graph.Graph[String, Int] = @graph.Graph::new()
  let a = g.add_node("A")
  let b = g.add_node("B")
  let c = g.add_node("C")
  g.add_edge(a, b, 1) |> ignore
  g.add_edge(b, c, 2) |> ignore
  g.add_edge(a, c, 3) |> ignore
  assert_eq(g.edge_count(), 3)
  let removed = g.remove_node(b)
  match removed {
  Some(x) => assert_eq(x, "B")
  None => assert_eq(true, false)
}
  assert_eq(g.node_count(), 2)
  assert_eq(g.edge_count(), 1)
  assert_eq(g.contains_node(b), false)
}

///|
test "remove_edge" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let e = g.add_edge(a, b, 99)
  assert_eq(g.edge_count(), 1)
  let removed = g.remove_edge(e)
  match removed {
  Some(x) => assert_eq(x, 99)
  None => assert_eq(true, false)
}
  assert_eq(g.edge_count(), 0)
  assert_eq(g.contains_edge(e), false)
}

///|
test "remove_edge undirected updates both sides" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new_undirected()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let e = g.add_edge(a, b, 42)
  g.remove_edge(e) |> ignore
  // Neither side should list the edge.
  let a_ns : Array[(@graph.NodeIndex, @graph.EdgeIndex)] = g
    .neighbors(a)
    .collect()
  let b_ns : Array[(@graph.NodeIndex, @graph.EdgeIndex)] = g
    .neighbors(b)
    .collect()
  assert_eq(a_ns.length(), 0)
  assert_eq(b_ns.length(), 0)
}

///|
test "remove_edge returns None for invalid index" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let dummy = @graph.EdgeIndex::{ index: 999 }
  match g.remove_edge(dummy) {
  Some(_) => assert_eq(true, false)
  None => ()
}
}

///|
test "remove_edge returns None for already removed" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let e = g.add_edge(a, b, 10)
  g.remove_edge(e) |> ignore
  match g.remove_edge(e) {
  Some(_) => assert_eq(true, false)
  None => ()
}
}

//----------------------------------------------------------------------
// Parallel edges
//----------------------------------------------------------------------

///|
test "parallel edges multiple between same nodes" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  g.add_edge(a, b, 1) |> ignore
  g.add_edge(a, b, 2) |> ignore
  g.add_edge(a, b, 3) |> ignore
  assert_eq(g.edge_count(), 3)
  let a_out_edges : Array[@graph.EdgeIndex] = g.edges(a).collect()
  assert_eq(a_out_edges.length(), 3)
  let connecting : Array[@graph.EdgeIndex] = g.edges_connecting(a, b).collect()
  assert_eq(connecting.length(), 3)
}

///|
test "parallel edges find_edge returns first" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let e1 = g.add_edge(a, b, 1)
  g.add_edge(a, b, 2) |> ignore
  match g.find_edge(a, b) {
    Some(edge) => assert_eq(edge.index, e1.index)
    None => assert_eq(true, false)
  }
}

///|
test "parallel edges remove one edge at a time" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let e1 = g.add_edge(a, b, 1)
  let e2 = g.add_edge(a, b, 2)
  g.remove_edge(e1) |> ignore
  assert_eq(g.edge_count(), 1)
  // e2 still exists and is findable.
  match g.find_edge(a, b) {
    Some(edge) => assert_eq(edge.index, e2.index)
    None => assert_eq(true, false)
  }
}

//----------------------------------------------------------------------
// Clear
//----------------------------------------------------------------------

///|
test "clear empties graph" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  g.add_edge(a, b, 10) |> ignore
  g.clear()
  assert_eq(g.node_count(), 0)
  assert_eq(g.edge_count(), 0)
  assert_eq(g.node_indices().length(), 0)
}

///|
test "clear then reuse" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  g.add_node(1) |> ignore
  g.clear()
  let a = g.add_node(99)
  assert_eq(g.node_count(), 1)
  match g.node_weight(a) {
  Some(x) => assert_eq(x, 99)
  None => assert_eq(true, false)
}
}

//----------------------------------------------------------------------
// Free-list reuse
//----------------------------------------------------------------------

///|
test "free_list reuses node index after removal" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  g.add_node(1) |> ignore
  let b = g.add_node(2)
  g.add_node(3) |> ignore
  g.remove_node(b) |> ignore
  let d = g.add_node(4)
  // d should reuse b's index (1)
  assert_eq(d.index, 1)
  assert_eq(g.node_count(), 3)
}

//----------------------------------------------------------------------
// Access and query
//----------------------------------------------------------------------

///|
test "node_weight returns None for invalid" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let dummy = @graph.NodeIndex::{ index: 100 }
  match g.node_weight(dummy) {
  Some(_) => assert_eq(true, false)
  None => ()
}
}

///|
test "set_node_weight" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  g.set_node_weight(a, 99)
  match g.node_weight(a) {
  Some(x) => assert_eq(x, 99)
  None => assert_eq(true, false)
}
}

///|
test "set_node_weight on invalid is no-op" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let dummy = @graph.NodeIndex::{ index: 100 }
  g.set_node_weight(dummy, 42) // should not panic
  assert_eq(true, true)
}

///|
test "contains_node" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  assert_eq(g.contains_node(a), true)
  let dummy = @graph.NodeIndex::{ index: 999 }
  assert_eq(g.contains_node(dummy), false)
}

///|
test "contains_edge" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let e = g.add_edge(a, b, 10)
  assert_eq(g.contains_edge(e), true)
  let dummy = @graph.EdgeIndex::{ index: 999 }
  assert_eq(g.contains_edge(dummy), false)
}

//----------------------------------------------------------------------
// Degree and neighbors
//----------------------------------------------------------------------

///|
test "out_degree" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, 1) |> ignore
  g.add_edge(a, c, 2) |> ignore
  assert_eq(g.out_degree(a), 2)
  assert_eq(g.out_degree(b), 0)
  assert_eq(g.out_degree(c), 0)
}

///|
test "out_degree invalid node" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let dummy = @graph.NodeIndex::{ index: 999 }
  assert_eq(g.out_degree(dummy), 0)
}

///|
test "in_degree directed" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  g.add_edge(a, b, 1) |> ignore
  assert_eq(g.in_degree(a), 0)
  assert_eq(g.in_degree(b), 1)
}

///|
test "in_degree undirected equals out_degree" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new_undirected()
  let a = g.add_node(1)
  let b = g.add_node(2)
  g.add_edge(a, b, 1) |> ignore
  assert_eq(g.in_degree(a), 1)
  assert_eq(g.in_degree(b), 1)
}

///|
test "neighbors on node with no edges" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let ns : Array[(@graph.NodeIndex, @graph.EdgeIndex)] = g
    .neighbors(a)
    .collect()
  assert_eq(ns.length(), 0)
}

///|
test "neighbors invalid node" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let dummy = @graph.NodeIndex::{ index: 999 }
  let ns : Array[(@graph.NodeIndex, @graph.EdgeIndex)] = g
    .neighbors(dummy)
    .collect()
  assert_eq(ns.length(), 0)
}

///|
test "edges returns outgoing edges" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, 1) |> ignore
  g.add_edge(a, c, 2) |> ignore
  let out : Array[@graph.EdgeIndex] = g.edges(a).collect()
  assert_eq(out.length(), 2)
}

///|
test "edges_connecting returns parallel edges" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  g.add_edge(a, b, 1) |> ignore
  g.add_edge(a, b, 2) |> ignore
  let conn : Array[@graph.EdgeIndex] = g.edges_connecting(a, b).collect()
  assert_eq(conn.length(), 2)
}

///|
test "edges_connecting no edge returns empty" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let conn : Array[@graph.EdgeIndex] = g.edges_connecting(a, b).collect()
  assert_eq(conn.length(), 0)
}

//----------------------------------------------------------------------
// Iteration
//----------------------------------------------------------------------

///|
test "node_indices returns all live nodes" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  g.add_node(1) |> ignore
  g.add_node(2) |> ignore
  let ns = g.node_indices()
  assert_eq(ns.length(), 2)
}

///|
test "node_indices after removal" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  g.add_node(2) |> ignore
  g.remove_node(a) |> ignore
  let ns = g.node_indices()
  assert_eq(ns.length(), 1)
}

///|
test "edge_indices returns all live edges" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  g.add_edge(a, b, 10) |> ignore
  g.add_edge(b, a, 20) |> ignore
  let es = g.edge_indices()
  assert_eq(es.length(), 2)
}

///|
test "edge_indices after removal" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let e = g.add_edge(a, b, 10)
  g.remove_edge(e) |> ignore
  let es = g.edge_indices()
  assert_eq(es.length(), 0)
}

//----------------------------------------------------------------------
// max_node_index
//----------------------------------------------------------------------

///|
test "max_node_index empty graph" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  assert_eq(g.max_node_index(), 0)
}

///|
test "max_node_index with nodes" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  g.add_node(1) |> ignore
  g.add_node(2) |> ignore
  g.add_node(3) |> ignore
  assert_eq(g.max_node_index(), 3)
}

///|
test "max_node_index after remove and reuse" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  g.add_node(2) |> ignore
  g.add_node(3) |> ignore
  g.remove_node(a) |> ignore
  // max_node_index scans live nodes, so should reflect current max.
  let max_idx = g.max_node_index()
  assert_eq(max_idx >= 3, true)
}

//----------------------------------------------------------------------
// Edge cases: empty graph, single node, self-loop
//----------------------------------------------------------------------

///|
test "empty graph queries" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  assert_eq(g.node_count(), 0)
  assert_eq(g.edge_count(), 0)
  assert_eq(g.node_indices().length(), 0)
  assert_eq(g.edge_indices().length(), 0)
  assert_eq(g.is_directed(), true)
}

///|
test "single node no edges" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(42)
  assert_eq(g.node_count(), 1)
  assert_eq(g.edge_count(), 0)
  assert_eq(g.out_degree(a), 0)
  assert_eq(g.in_degree(a), 0)
  let ns : Array[(@graph.NodeIndex, @graph.EdgeIndex)] = g
    .neighbors(a)
    .collect()
  assert_eq(ns.length(), 0)
}

///|
test "self_loop" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  g.add_edge(a, a, 10) |> ignore
  assert_eq(g.edge_count(), 1)
  assert_eq(g.out_degree(a), 1)
  assert_eq(g.in_degree(a), 1)
  let ns : Array[(@graph.NodeIndex, @graph.EdgeIndex)] = g
    .neighbors(a)
    .collect()
  assert_eq(ns.length(), 1)
}

///|
test "self_loop removal" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let e = g.add_edge(a, a, 10)
  g.remove_edge(e) |> ignore
  assert_eq(g.edge_count(), 0)
  assert_eq(g.out_degree(a), 0)
}

///|
test "disconnected graph" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, 1) |> ignore
  // c is isolated.
  assert_eq(g.node_count(), 3)
  assert_eq(g.edge_count(), 1)
  let ns : Array[(@graph.NodeIndex, @graph.EdgeIndex)] = g
    .neighbors(c)
    .collect()
  assert_eq(ns.length(), 0)
}
