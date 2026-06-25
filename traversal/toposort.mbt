// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Topological sort for directed graphs.

///|
/// Performs a topological sort using Kahn's algorithm (in-degree counting
/// with a FIFO queue).
///
/// Topological order is a linear ordering of nodes such that for every
/// directed edge `u -> v`, node `u` appears before `v` in the ordering.
/// Such an ordering exists if and only if the graph is a directed acyclic
/// graph (DAG).
///
/// # Returns
///
/// * `Ok(order : Array[@graph.NodeIndex])` — a valid topological ordering
/// * `Err(@errors.ToposortError::NotDirected)` — the graph is undirected
/// * `Err(@errors.ToposortError::HasCycle(node))` — the graph contains a
///   directed cycle
///
/// # Algorithm (Kahn, 1962)
///
/// 1. Compute the in-degree of every node by scanning all edges (O(E)).
/// 2. Push every node with in-degree zero onto a deque.
/// 3. While the deque is non-empty, pop a node `u`, append it to the
///    result, then for each outgoing edge `u -> v`, decrement `v`'s
///    in-degree. If `v`'s in-degree reaches zero, push it.
/// 4. If the result contains fewer nodes than the graph, the remaining
///    nodes participate in at least one cycle — return `Err(Cycle)` with
///    one such node.
///
/// # Complexity
///
/// * Time: O(V + E) — the initial in-degree scan visits every edge once,
///   and the main loop processes each node and edge once.
/// * Space: O(V) for the in-degree array, deque, and result.
///
/// # Example
///
/// A simple diamond DAG:
///
/// ```
/// let g = @graph.Graph::new()
/// let a = g.add_node("A")
/// let b = g.add_node("B")
/// let c = g.add_node("C")
/// let d = g.add_node("D")
/// g.add_edge(a, b, ())
/// g.add_edge(a, c, ())
/// g.add_edge(b, d, ())
/// g.add_edge(c, d, ())
/// match @traversal.toposort(g) {
///   Ok(order) => {
///     // 'A' must appear first, 'D' must appear last.
///     assert_eq!(order[0], a)
///     assert_eq!(order[3], d)
///   }
///   Err(_) => @test.fail()
/// }
/// ```
///
/// An undirected graph is rejected immediately:
///
/// ```
/// let g = @graph.Graph::new_undirected()
/// let a = g.add_node(1)
/// let b = g.add_node(2)
/// g.add_edge(a, b, ())
/// assert_eq!(@traversal.toposort(g).is_err(), true)
/// ```
pub fn[N, E] toposort(
  graph : @graph.Graph[N, E],
) -> Result[Array[@graph.NodeIndex], @errors.ToposortError] {
  // Topological order is only defined for directed graphs.
  if graph.is_undirected() {
    return Err(@errors.ToposortError::NotDirected)
  }

  let nodes = graph.node_indices()
  let node_count = nodes.length()

  // Empty graph — vacuously a DAG.
  if node_count == 0 {
    return Ok([])
  }

  // --- Phase 1: compute in-degrees (O(E) single pass) ---
  let in_deg : Array[Int] = Array::makei(graph.max_node_index(), fn(_) { 0 })
  for edge in graph.edge_indices() {
    match graph.edge_target(edge) {
      Some(v) => in_deg[v.index] = in_deg[v.index] + 1
      None => ()
    }
  }

  // --- Phase 2: seed the queue with zero-in-degree nodes ---
  let queue : @deque.Deque[@graph.NodeIndex] = @deque.Deque([])
  for node in nodes {
    if in_deg[node.index] == 0 {
      queue.push_back(node)
    }
  }

  // --- Phase 3: Kahn's main loop ---
  let result : Array[@graph.NodeIndex] = []
  while !queue.is_empty() {
    match queue.pop_front() {
      Some(u) => {
        result.push(u)
        // Iterate over outgoing edges of u; for each target v,
        // decrement its in-degree and enqueue it if it hits zero.
        for edge in graph.edges(u) {
          match graph.edge_target(edge) {
            Some(v) => {
              in_deg[v.index] = in_deg[v.index] - 1
              if in_deg[v.index] == 0 {
                queue.push_back(v)
              }
            }
            None => ()
          }
        }
      }
      None => break
    }
  }

  // --- Phase 4: cycle detection ---
  if result.length() != node_count {
    // At least one cycle exists.  Find a node still stuck with a
    // positive in-degree and return it in the error.
    for node in nodes {
      if in_deg[node.index] > 0 {
        return Err(@errors.ToposortError::HasCycle(node))
      }
    }
    // Should be unreachable, but return a safe fallback.
    return Err(@errors.ToposortError::HasCycle(@graph.NodeIndex::{ index: 0 }))
  }

  Ok(result)
}
