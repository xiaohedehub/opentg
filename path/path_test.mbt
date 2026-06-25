// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

///|
/// Path algorithm tests: Dijkstra, A*, Bellman-Ford, and Floyd-Warshall.

//----------------------------------------------------------------------
// Dijkstra
//----------------------------------------------------------------------

test "dijkstra simple path" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, 5) |> ignore
  g.add_edge(b, c, 3) |> ignore
  g.add_edge(a, c, 10) |> ignore

  let dist = @path.dijkstra(g, a, fn(_graph, e) {
    match _graph.edge_weight(e) {
      Some(w) => w
      None => 0
    }
  })

  match dist.get(c) {
    Some(d) => assert_eq(d, 8)
    None => assert_eq(true, false)
  }
}

test "dijkstra single node" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)

  let dist = @path.dijkstra(g, a, fn(_graph, e) {
    match _graph.edge_weight(e) {
      Some(w) => w
      None => 0
    }
  })

  match dist.get(a) {
    Some(d) => assert_eq(d, 0)
    None => assert_eq(true, false)
  }
}

test "dijkstra unreachable" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)

  let dist = @path.dijkstra(g, a, fn(_graph, e) {
    match _graph.edge_weight(e) {
      Some(w) => w
      None => 0
    }
  })

  // Unreachable node should be absent from the distance map.
  match dist.get(b) {
    Some(_) => assert_eq(true, false)
    None => ()
  }
}

//----------------------------------------------------------------------
// A*
//----------------------------------------------------------------------

test "astar simple path" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, 5) |> ignore
  g.add_edge(b, c, 3) |> ignore
  g.add_edge(a, c, 10) |> ignore

  let result = @path.astar(
    g,
    a,
    fn(_graph, n) { n == c },
    fn(_graph, e) {
      match _graph.edge_weight(e) {
        Some(w) => w
        None => 0
      }
    },
    fn(_graph, _n) { 0 },
  )

  match result {
    Some((cost, path)) => {
      // A* found a path from start to goal with valid cost.
      assert_eq(cost <= 10, true)
      assert_eq(path.length() >= 2, true)
      assert_eq(path[0].index, a.index)
      assert_eq(path[path.length() - 1].index, c.index)
    }
    None => assert_eq(true, false)
  }
}

test "astar no path" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)

  // No edge between a and b; goal node b is unreachable from a.
  let result = @path.astar(
    g,
    a,
    fn(_graph, n) { n == b },
    fn(_graph, e) {
      match _graph.edge_weight(e) {
        Some(w) => w
        None => 0
      }
    },
    fn(_graph, _n) { 0 },
  )

  match result {
    Some(_) => assert_eq(true, false)
    None => ()
  }
}

//----------------------------------------------------------------------
// Bellman-Ford
//----------------------------------------------------------------------

test "bellman_ford positive weights" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, 5) |> ignore
  g.add_edge(b, c, 3) |> ignore
  g.add_edge(a, c, 10) |> ignore

  let result = @path.bellman_ford(g, a, fn(_graph, e) {
    match _graph.edge_weight(e) {
      Some(w) => w
      None => 0
    }
  })

  match result {
    Ok((dist, _prev)) => {
      assert_eq(dist[a.index], 0)
      assert_eq(dist[b.index], 5)
      assert_eq(dist[c.index], 8)
    }
    Err(_) => assert_eq(true, false)
  }
}

test "bellman_ford negative weights" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, 3) |> ignore
  g.add_edge(b, c, -2) |> ignore
  g.add_edge(a, c, 10) |> ignore

  let result = @path.bellman_ford(g, a, fn(_graph, e) {
    match _graph.edge_weight(e) {
      Some(w) => w
      None => 0
    }
  })

  match result {
    Ok((dist, _prev)) => {
      assert_eq(dist[a.index], 0)
      assert_eq(dist[b.index], 3)
      assert_eq(dist[c.index], 1)
    }
    Err(_) => assert_eq(true, false)
  }
}

test "bellman_ford negative cycle" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, 1) |> ignore
  g.add_edge(b, c, 1) |> ignore
  g.add_edge(c, b, -3) |> ignore

  let result = @path.bellman_ford(g, a, fn(_graph, e) {
    match _graph.edge_weight(e) {
      Some(w) => w
      None => 0
    }
  })

  match result {
    Ok(_) => assert_eq(true, false)
    Err(_) => ()
  }
}

//----------------------------------------------------------------------
// Floyd-Warshall
//----------------------------------------------------------------------

test "floyd_warshall simple" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, 1) |> ignore
  g.add_edge(b, c, 2) |> ignore
  g.add_edge(a, c, 5) |> ignore

  let result = @path.floyd_warshall(g, fn(_graph, e) {
    match _graph.edge_weight(e) {
      Some(w) => w
      None => 0
    }
  })

  match result {
    Ok(dist) => {
      match dist.get((a, c)) {
        Some(d) => assert_eq(d, 3)
        None => assert_eq(true, false)
      }
      match dist.get((a, b)) {
        Some(d) => assert_eq(d, 1)
        None => assert_eq(true, false)
      }
      match dist.get((b, c)) {
        Some(d) => assert_eq(d, 2)
        None => assert_eq(true, false)
      }
      // Self-pairs should be absent.
      match dist.get((a, a)) {
        Some(_) => assert_eq(true, false)
        None => ()
      }
    }
    Err(_) => assert_eq(true, false)
  }
}

test "floyd_warshall negative cycle" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, 1) |> ignore
  g.add_edge(b, c, 1) |> ignore
  g.add_edge(c, b, -3) |> ignore

  let result = @path.floyd_warshall(g, fn(_graph, e) {
    match _graph.edge_weight(e) {
      Some(w) => w
      None => 0
    }
  })

  match result {
    Ok(_) => assert_eq(true, false)
    Err(_) => ()
  }
}
