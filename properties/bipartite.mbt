// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Bipartite graph check using BFS 2-coloring.

///|
/// Checks whether a graph is bipartite using BFS 2-coloring.
///
/// A graph is **bipartite** if its nodes can be partitioned into two sets (colors
/// 0 and 1) such that every edge connects a node of one color to a node of the
/// other color. Equivalently, a graph is bipartite if and only if it contains no
/// cycle of odd length.
///
/// # Algorithm
///
/// Each node is colored `0` or `1` during a BFS traversal. Initially every node
/// is `-1` (uncolored). For each connected component, the first node is assigned
/// color `0` and its neighbors are colored `1`, their neighbors `0`, and so on.
/// If the BFS encounters an edge whose two endpoints already share the same
/// color, the graph is not bipartite.
///
/// # Graph-type behavior
///
/// Works for both directed and undirected graphs, though the bipartite property
/// is most natural on undirected graphs. For a directed graph the check is
/// performed along the directed adjacency — an edge `u → v` asserts that
/// `u` and `v` have opposite colors.
///
/// # Complexity
///
/// * **Time:**  O(V + E) — every node is enqueued at most once and every
///   adjacency entry is examined once.
/// * **Space:** O(V) — stores one integer (color) per node plus the BFS queue.
///
/// # Example
///
/// ```
/// // A triangle is not bipartite (odd cycle of length 3)
/// let g = @graph.Graph::new_undirected()
/// let a = g.add_node(())
/// let b = g.add_node(())
/// let c = g.add_node(())
/// g.add_edge(a, b, ())
/// g.add_edge(b, c, ())
/// assert_eq!(@properties.is_bipartite(g), true)
/// g.add_edge(a, c, ())
/// assert_eq!(@properties.is_bipartite(g), false)
/// ```
pub fn[N, E] is_bipartite(graph : @graph.Graph[N, E]) -> Bool {
  let nodes = graph.node_indices()
  let n = nodes.length()
  // An empty graph is trivially bipartite.
  if n == 0 {
    return true
  }

  // Determine the array size by scanning the maximum node index.
  // Indices can be sparse when nodes have been removed, so we cannot
  // rely on `nodes.length()` alone.
  let size = graph.max_node_index()
  // Color scheme: -1 = uncolored, 0 = first color, 1 = second color.
  let color : Array[Int] = Array::makei(size, fn(_) { -1 })

  for start in nodes {
    // Skip nodes that were already colored by a previous BFS component.
    if color[start.index] != -1 {
      continue
    }

    // Begin a new BFS from this uncolored node.
    let queue : @deque.Deque[@graph.NodeIndex] = @deque.Deque([])
    queue.push_back(start)
    color[start.index] = 0

    while queue.length() > 0 {
      match queue.pop_front() {
        Some(u) => {
          let cur_color = color[u.index]
          let next_color = if cur_color == 0 { 1 } else { 0 }

          for pair in graph.neighbors(u) {
            let (v, _edge) = pair
            if color[v.index] == -1 {
              // Uncolored neighbor — paint with the opposite color.
              color[v.index] = next_color
              queue.push_back(v)
            } else if color[v.index] == cur_color {
              // Conflict: same color on both endpoints of an edge.
              return false
            }
            // Otherwise the neighbor already has the opposite color — ok.
          }
        }
        None => ()
      }
    }
  }

  // All components successfully 2-colored.
  true
}
