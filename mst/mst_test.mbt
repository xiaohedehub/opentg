// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

//----------------------------------------------------------------------
// Kruskal tests
//----------------------------------------------------------------------

///|
test "kruskal triangle" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new_undirected()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, 5) |> ignore
  g.add_edge(b, c, 3) |> ignore
  g.add_edge(a, c, 10) |> ignore
  match
    @mst.mst_kruskal(g, fn(graph, e) {
      match graph.edge_weight(e) {
        Some(w) => w
        None => 0
      }
    }) {
    Ok(mst) => {
      assert_eq(mst.length(), 2)
      let mut total = 0
      for edge in mst {
        match g.edge_weight(edge) {
          Some(w) => total = total + w
          None => ()
        }
      }
      assert_eq(total, 8)
    }
    Err(_) => @test.fail("expected Ok but got Err")
  }
}

///|
test "kruskal single node" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new_undirected()
  g.add_node(1) |> ignore
  match
    @mst.mst_kruskal(g, fn(graph, e) {
      match graph.edge_weight(e) {
        Some(w) => w
        None => 0
      }
    }) {
    Ok(mst) => assert_eq(mst.length(), 0)
    Err(_) => @test.fail("expected Ok but got Err")
  }
}

///|
test "kruskal directed graph" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  g.add_edge(a, b, 5) |> ignore
  match
    @mst.mst_kruskal(g, fn(graph, e) {
      match graph.edge_weight(e) {
        Some(w) => w
        None => 0
      }
    }) {
    Ok(_) => @test.fail("expected Err but got Ok")
    Err(_) => ()
  }
}

///|
test "kruskal empty graph" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new_undirected()
  match
    @mst.mst_kruskal(g, fn(graph, e) {
      match graph.edge_weight(e) {
        Some(w) => w
        None => 0
      }
    }) {
    Ok(mst) => assert_eq(mst.length(), 0)
    Err(_) => @test.fail("expected Ok but got Err")
  }
}

//----------------------------------------------------------------------
// Prim tests
//----------------------------------------------------------------------

///|
test "prim triangle" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new_undirected()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  g.add_edge(a, b, 5) |> ignore
  g.add_edge(b, c, 3) |> ignore
  g.add_edge(a, c, 10) |> ignore
  match
    @mst.mst_prim(g, a, fn(graph, e) {
      match graph.edge_weight(e) {
        Some(w) => w
        None => 0
      }
    }) {
    Ok(mst) =>
      // MST of a connected undirected graph with V nodes has V-1 edges.
      assert_eq(mst.length(), 2)
    Err(_) => @test.fail("expected Ok but got Err")
  }
}

///|
test "prim directed graph" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new()
  let a = g.add_node(1)
  let b = g.add_node(2)
  g.add_edge(a, b, 5) |> ignore
  match
    @mst.mst_prim(g, a, fn(graph, e) {
      match graph.edge_weight(e) {
        Some(w) => w
        None => 0
      }
    }) {
    Ok(_) => @test.fail("expected Err but got Ok")
    Err(_) => ()
  }
}

///|
test "prim single node" {
  let g : @graph.Graph[Int, Int] = @graph.Graph::new_undirected()
  let a = g.add_node(1)
  match
    @mst.mst_prim(g, a, fn(graph, e) {
      match graph.edge_weight(e) {
        Some(w) => w
        None => 0
      }
    }) {
    Ok(mst) => assert_eq(mst.length(), 0)
    Err(_) => @test.fail("expected Ok but got Err")
  }
}

//----------------------------------------------------------------------
// Cross-algorithm verification
//----------------------------------------------------------------------

///|
test "mst matching weights" {
  // Use a chain graph a-1-b-2-c-3-d so that both algorithms produce the
  // same total weight regardless of heap ordering.
  let g : @graph.Graph[Int, Int] = @graph.Graph::new_undirected()
  let a = g.add_node(1)
  let b = g.add_node(2)
  let c = g.add_node(3)
  let d = g.add_node(4)
  g.add_edge(a, b, 1) |> ignore
  g.add_edge(b, c, 2) |> ignore
  g.add_edge(c, d, 3) |> ignore

  let kruskal_total = match
    @mst.mst_kruskal(g, fn(graph, e) {
      match graph.edge_weight(e) {
        Some(w) => w
        None => 0
      }
    }) {
    Ok(mst) => {
      let mut total = 0
      for edge in mst {
        match g.edge_weight(edge) {
          Some(w) => total = total + w
          None => ()
        }
      }
      total
    }
    Err(_) => {
      @test.fail("kruskal returned Err")
      0
    }
  }

  let prim_total = match
    @mst.mst_prim(g, a, fn(graph, e) {
      match graph.edge_weight(e) {
        Some(w) => w
        None => 0
      }
    }) {
    Ok(mst) => {
      let mut total = 0
      for edge in mst {
        match g.edge_weight(edge) {
          Some(w) => total = total + w
          None => ()
        }
      }
      total
    }
    Err(_) => {
      @test.fail("prim returned Err")
      0
    }
  }

  // Both algorithms MUST produce the same total MST weight.
  assert_eq(kruskal_total, prim_total)
  // The chain a-b-c-d has MST weight 1+2+3 = 6.
  assert_eq(kruskal_total, 6)
}
