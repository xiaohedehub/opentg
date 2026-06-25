// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Reachability check using BFS.

///|
/// Checks if there exists a path from `from` to `to`.
///
/// Uses BFS for efficient reachability checking.
///
/// # Complexity: O(V + E)
pub fn[N, E] has_path(
  graph : @graph.Graph[N, E],
  from : @graph.NodeIndex,
  to : @graph.NodeIndex,
) -> Bool {
  if from == to {
    return true
  }

  let visited : @hashset.HashSet[@graph.NodeIndex] = @hashset.HashSet([])
  let queue : @deque.Deque[@graph.NodeIndex] = @deque.Deque([])

  queue.push_back(from)
  visited.add(from)

  while !queue.is_empty() {
    match queue.pop_front() {
      Some(node) =>
        for pair in graph.neighbors(node) {
          let (neighbor, _edge) = pair
          if neighbor == to {
            return true
          }
          if !visited.contains(neighbor) {
            visited.add(neighbor)
            queue.push_back(neighbor)
          }
        }
      None => ()
    }
  }

  false
}
