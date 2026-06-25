// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Kruskal's Minimum Spanning Tree algorithm.
//
// Complexity: O(E log E)

//----------------------------------------------------------------------
// Union-Find (Disjoint Set Union) with path compression and union by rank
//----------------------------------------------------------------------

///|
/// Internal disjoint-set for Kruskal's algorithm.
///
/// `parent[i]` stores the parent of element `i` (or `i` itself for roots).
/// `rank[i]` stores an upper bound on the height of the tree rooted at `i`.
priv struct UnionFind {
  parent : Array[Int]
  rank : Array[Int]
}

///|
/// Creates a new UnionFind with `size` elements, each initially in its own set.
fn UnionFind::new(size : Int) -> UnionFind {
  {
    parent: Array::makei(size, fn(i) { i }),
    rank: Array::makei(size, fn(_) { 0 }),
  }
}

///|
/// Finds the representative (root) of the set containing `x`.
///
/// Applies path compression: every node along the lookup path is
/// relinked directly to the root, flattening the tree for future queries.
fn UnionFind::find(self : UnionFind, x : Int) -> Int {
  if self.parent[x] != x {
    self.parent[x] = self.find(self.parent[x])
  }
  self.parent[x]
}

///|
/// Merges the sets containing `x` and `y`.
///
/// Uses union-by-rank: the shorter tree is attached under the taller one.
/// Returns `true` if a merge occurred, `false` if `x` and `y` were
/// already in the same set.
fn UnionFind::union(self : UnionFind, x : Int, y : Int) -> Bool {
  let rx = self.find(x)
  let ry = self.find(y)
  if rx == ry {
    return false
  }
  if self.rank[rx] < self.rank[ry] {
    self.parent[rx] = ry
  } else if self.rank[rx] > self.rank[ry] {
    self.parent[ry] = rx
  } else {
    self.parent[ry] = rx
    self.rank[rx] = self.rank[rx] + 1
  }
  true
}

//----------------------------------------------------------------------
// Kruskal's MST
//----------------------------------------------------------------------

///|
/// Compute a Minimum Spanning Forest using Kruskal's algorithm.
///
/// Returns the edge indices that form the MST. If the graph is disconnected,
/// the result is a minimum spanning forest (one tree per connected component).
///
/// # Requirements
///
/// The graph **must** be undirected. Passing a directed graph returns
/// `Err(DirectedGraphNotSupported)`.
///
/// # Parameters
///
/// * `graph` — the input graph (must be undirected)
/// * `edge_weight` — a function `(graph, edge) -> Int` returning the integer
///   weight of a given edge. Smaller values indicate "cheaper" edges and are
///   preferred by the algorithm.
///
/// # Returns
///
/// * `Ok(edges)` — array of `EdgeIndex` values forming the MST (or a
///   spanning forest for disconnected graphs). Empty for 0 or 1 nodes.
/// * `Err(DirectedGraphNotSupported)` — the graph is directed.
///
/// # Complexity
///
/// * **Time:**  O(E log E) — dominated by edge sorting
/// * **Space:** O(V + E) — union-find arrays plus the weighted-edge collection
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new_undirected()
/// let n0 = g.add_node("A")
/// let n1 = g.add_node("B")
/// let n2 = g.add_node("C")
/// let e0 = g.add_edge(n0, n1, 5)
/// let e1 = g.add_edge(n1, n2, 3)
/// let e2 = g.add_edge(n0, n2, 10)
///
/// match @mst.mst_kruskal(g, fn(graph, e) {
///   match graph.edge_weight(e) {
///     Some(w) => w
///     None => 0
///   }
/// }) {
///   Ok(mst) => {
///     // MST should contain e1 (weight 3) and e0 (weight 5)
///     assert_eq!(mst.length(), 2)
///   }
///   Err(_) => @test.fail()
/// }
/// ```
pub fn[N, E] mst_kruskal(
  graph : @graph.Graph[N, E],
  edge_weight : (@graph.Graph[N, E], @graph.EdgeIndex) -> Int,
) -> Result[Array[@graph.EdgeIndex], @errors.DirectedGraphNotSupported] {
  // Undirected graphs only — directed edges break the MST contract.
  if graph.is_directed() {
    return Err(@errors.DirectedGraphNotSupported::new())
  }

  let edges = graph.edge_indices()
  if edges.length() == 0 {
    return Ok([])
  }

  // Determine the largest node index so union-find arrays can be
  // indexed directly by `NodeIndex.index`.
  let size = graph.max_node_index()

  // Collect (weight, edge) pairs.
  let weighted : Array[(Int, @graph.EdgeIndex)] = Array::new()
  for edge in edges {
    weighted.push((edge_weight(graph, edge), edge))
  }

  // Sort edges by weight in ascending order — the core of Kruskal's.
  weighted.sort_by(fn(a, b) { a.0.compare(b.0) })

  let uf : UnionFind = UnionFind::new(size)
  let mst_edges : Array[@graph.EdgeIndex] = Array::new()

  // Greedily add the lightest edge that does not create a cycle.
  for pair in weighted {
    let edge = pair.1
    match graph.edge_source(edge) {
      Some(source) =>
        match graph.edge_target(edge) {
          Some(target) =>
            if uf.union(source.index, target.index) {
              mst_edges.push(edge)
            }
          None => ()
        }
      None => ()
    }
  }

  Ok(mst_edges)
}
