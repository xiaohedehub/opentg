// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

///|
/// DFS (Depth-First Search) traversal events.
///
/// `Discover` is emitted when a node is first encountered (pre-order).
/// `Finish` is emitted after all descendants have been processed (post-order).
pub(all) enum DfsEvent {
  Discover(@graph.NodeIndex)
  Finish(@graph.NodeIndex)
}

///|
/// Performs iterative depth-first search from `start`.
///
/// Returns an array of `DfsEvent` values in traversal order.
/// Uses an explicit stack to avoid recursion limits.
///
/// # Complexity
///
/// Time: O(V + E), Space: O(V)
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// let a = g.add_node(1)
/// let b = g.add_node(2)
/// g.add_edge(a, b, ())
/// let events = @traversal.dfs(g, a)
/// // events[0] is Discover(a)
/// // events contains Discover(b), Finish(b), Finish(a)
/// ```
pub fn[N, E] dfs(
  graph : @graph.Graph[N, E],
  start : @graph.NodeIndex,
) -> Array[DfsEvent] {
  let events : Array[DfsEvent] = Array::new()
  let visited : @hashset.HashSet[@graph.NodeIndex] = @hashset.HashSet([])

  // Stack entries: (node, is_finish)
  // is_finish=false means "enter" (Discovery), true means "exit" (Finish)
  let stack_nodes : Array[@graph.NodeIndex] = [start]
  let stack_finish : Array[Bool] = [false]

  while stack_nodes.length() > 0 {
    match (stack_nodes.pop(), stack_finish.pop()) {
      (Some(node), Some(is_finish)) =>
        if is_finish {
          events.push(Finish(node))
        } else if visited.contains(node) {
          // already visited
        } else {
          visited.add(node)
          events.push(Discover(node))

          // Push finish for this node (will fire after all neighbors)
          stack_nodes.push(node)
          stack_finish.push(true)

          // Push unvisited neighbors in reverse order
          let neighbors : Array[(@graph.NodeIndex, @graph.EdgeIndex)] = graph
            .neighbors(node)
            .collect()
          let mut j = neighbors.length()
          while j > 0 {
            j = j - 1
            let (neighbor, _edge) = neighbors[j]
            if !visited.contains(neighbor) {
              stack_nodes.push(neighbor)
              stack_finish.push(false)
            }
          }
        }
      _ => ()
    }
  }

  events
}
