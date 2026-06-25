// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

///|
/// BFS (Breadth-First Search) traversal of a graph.
///
/// Starting from `start`, BFS explores all nodes at the current depth level
/// before advancing to nodes at the next depth. Internally it uses a `Deque`
/// for the FIFO queue and a `HashSet` to track visited nodes, so each node is
/// enqueued and processed exactly once.
///
/// # Complexity
///
/// * **Time:**  O(V + E) — every vertex is visited once and every edge is
///   examined once.
/// * **Space:** O(V) — the visited set and the queue can each hold up to V
///   entries.
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// let n0 = g.add_node(0)
/// let n1 = g.add_node(1)
/// let n2 = g.add_node(2)
/// g.add_edge(n0, n1, ())
/// g.add_edge(n1, n2, ())
///
/// let order = bfs(g, n0)
/// assert_eq!(order[0], n0)
/// assert_eq!(order.length(), 3)
/// ```
pub fn[N, E] bfs(
  graph : @graph.Graph[N, E],
  start : @graph.NodeIndex,
) -> Array[@graph.NodeIndex] {
  let visited : @hashset.HashSet[@graph.NodeIndex] = @hashset.HashSet([])
  let queue : @deque.Deque[@graph.NodeIndex] = @deque.Deque([])
  let result : Array[@graph.NodeIndex] = []

  visited.add(start)
  queue.push_back(start)

  while !queue.is_empty() {
    match queue.pop_front() {
      Some(current) => {
        result.push(current)
        for pair in graph.neighbors(current) {
          let neighbor = pair.0
          if !visited.contains(neighbor) {
            visited.add(neighbor)
            queue.push_back(neighbor)
          }
        }
      }
      None => ()
    }
  }

  result
}
