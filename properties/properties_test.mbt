// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

///|
/// Graph property tests.
test "is_cyclic_directed dag" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  let _ = g.add_edge(a, b, ())
  let _ = g.add_edge(b, c, ())
  assert_eq(@properties.is_cyclic_directed(g), false)
}

///|
test "is_cyclic_directed cycle" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let _ = g.add_edge(a, b, ())
  let _ = g.add_edge(b, a, ())
  assert_eq(@properties.is_cyclic_directed(g), true)
}

///|
test "is_cyclic_directed empty" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  assert_eq(@properties.is_cyclic_directed(g), false)
}

///|
test "is_cyclic_undirected tree" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new_undirected()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  let _ = g.add_edge(a, b, ())
  let _ = g.add_edge(b, c, ())
  assert_eq(@properties.is_cyclic_undirected(g), false)
}

///|
test "is_cyclic_undirected triangle" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new_undirected()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  let _ = g.add_edge(a, b, ())
  let _ = g.add_edge(b, c, ())
  let _ = g.add_edge(a, c, ())
  assert_eq(@properties.is_cyclic_undirected(g), true)
}

///|
test "is_bipartite bipartite" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  let _ = g.add_edge(a, b, ())
  let _ = g.add_edge(b, c, ())
  assert_eq(@properties.is_bipartite(g), true)
}

///|
test "is_bipartite odd cycle" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  let _ = g.add_edge(a, b, ())
  let _ = g.add_edge(b, c, ())
  let _ = g.add_edge(a, c, ())
  assert_eq(@properties.is_bipartite(g), false)
}

///|
test "is_bipartite empty" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  assert_eq(@properties.is_bipartite(g), true)
}

///|
test "has_path reachable" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let _ = g.add_edge(a, b, ())
  assert_eq(@properties.has_path(g, a, b), true)
}

///|
test "has_path not reachable" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  assert_eq(@properties.has_path(g, a, b), false)
}

///|
test "has_path same node" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  assert_eq(@properties.has_path(g, a, a), true)
}
