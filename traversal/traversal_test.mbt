// Copyright 2026. All rights reserved.
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

///|
/// Traversal algorithm tests: BFS, DFS, and topological sort.

//----------------------------------------------------------------------
// BFS tests
//----------------------------------------------------------------------

test "bfs simple path" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, ()) |> ignore
  g.add_edge(b, c, ()) |> ignore
  let order = @traversal.bfs(g, a)
  assert_eq(order.length(), 3)
  assert_eq(order[0].index, a.index)
  assert_eq(order[1].index, b.index)
  assert_eq(order[2].index, c.index)
}

///|
test "bfs single node" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let order = @traversal.bfs(g, a)
  assert_eq(order.length(), 1)
  assert_eq(order[0].index, a.index)
}

///|
test "bfs disconnected" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  g.add_node(3) |> ignore
  g.add_edge(a, b, ()) |> ignore
  let order = @traversal.bfs(g, a)
  assert_eq(order.length(), 2)
  assert_eq(order[0].index, a.index)
  assert_eq(order[1].index, b.index)
}

///|
test "bfs empty graph" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  assert_eq(g.node_count(), 0)
  // BFS on empty graph: the start node is returned even if not present
  let order = @traversal.bfs(g, @graph.NodeIndex::{ index: 0 })
  assert_eq(order.length(), 1)
}

//----------------------------------------------------------------------
// DFS tests
//----------------------------------------------------------------------

///|
test "dfs simple path" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, ()) |> ignore
  g.add_edge(b, c, ()) |> ignore
  let events = @traversal.dfs(g, a)
  assert_eq(events.length(), 6)
  // Discover(a)
  match events[0] {
    @traversal.Discover(node) => assert_eq(node.index, a.index)
    _ => assert_eq(true, false)
  }
  // Discover(b)
  match events[1] {
    @traversal.Discover(node) => assert_eq(node.index, b.index)
    _ => assert_eq(true, false)
  }
  // Discover(c)
  match events[2] {
    @traversal.Discover(node) => assert_eq(node.index, c.index)
    _ => assert_eq(true, false)
  }
  // Finish(c)
  match events[3] {
    @traversal.Finish(node) => assert_eq(node.index, c.index)
    _ => assert_eq(true, false)
  }
  // Finish(b)
  match events[4] {
    @traversal.Finish(node) => assert_eq(node.index, b.index)
    _ => assert_eq(true, false)
  }
  // Finish(a)
  match events[5] {
    @traversal.Finish(node) => assert_eq(node.index, a.index)
    _ => assert_eq(true, false)
  }
}

///|
test "dfs single node" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let events = @traversal.dfs(g, a)
  assert_eq(events.length(), 2)
  match events[0] {
    @traversal.Discover(node) => assert_eq(node.index, a.index)
    _ => assert_eq(true, false)
  }
  match events[1] {
    @traversal.Finish(node) => assert_eq(node.index, a.index)
    _ => assert_eq(true, false)
  }
}

///|
test "dfs empty graph" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  assert_eq(g.node_count(), 0)
  // DFS on empty graph: one Discover + one Finish event for the start
  let start = @graph.NodeIndex::{ index: 0 }
  let events = @traversal.dfs(g, start)
  assert_eq(events.length(), 2)
}

//----------------------------------------------------------------------
// Toposort tests
//----------------------------------------------------------------------

///|
test "toposort diamond dag" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  let d = g.add_node(4)
  g.add_edge(a, b, ()) |> ignore
  g.add_edge(a, c, ()) |> ignore
  g.add_edge(b, d, ()) |> ignore
  g.add_edge(c, d, ()) |> ignore
  match @traversal.toposort(g) {
    Ok(order) => {
      assert_eq(order.length(), 4)
      assert_eq(order[0].index, a.index)
      assert_eq(order[3].index, d.index)
    }
    Err(_) => assert_eq(true, false)
  }
}

///|
test "toposort cycle detection" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  g.add_edge(a, b, ()) |> ignore
  g.add_edge(b, a, ()) |> ignore
  match @traversal.toposort(g) {
    Ok(_) => assert_eq(true, false)
    Err(@errors.ToposortError::HasCycle(_)) => assert_eq(true, true)
    Err(_) => assert_eq(true, false)
  }
}

///|
test "toposort undirected rejection" {
  let g : @graph.Graph[Int, Unit] = @graph.Graph::new_undirected()
  let a = g.add_node(1)
  let b = g.add_node(2)
  g.add_edge(a, b, ()) |> ignore
  match @traversal.toposort(g) {
    Ok(_) => assert_eq(true, false)
    Err(@errors.ToposortError::NotDirected) => assert_eq(true, true)
    Err(_) => assert_eq(true, false)
  }
}

///|
test "toposort empty graph" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  match @traversal.toposort(g) {
    Ok(order) => assert_eq(order.length(), 0)
    Err(_) => assert_eq(true, false)
  }
}
