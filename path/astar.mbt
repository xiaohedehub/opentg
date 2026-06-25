// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// A* search algorithm for finding the shortest path in a graph.

///|
/// Performs A* search on a graph, returning the shortest path from `start`
/// to a goal node together with the total cost of that path.
///
/// A* combines the systematic exploration of Dijkstra's algorithm with a
/// heuristic function that estimates the remaining cost to the goal. When the
/// heuristic is **admissible** (never overestimates the true remaining cost),
/// A* is guaranteed to find an optimal path. When the heuristic is also
/// **consistent** (monotonic), each node is expanded at most once.
///
/// # How It Works
///
/// 1. Maintain a priority queue (min‑heap) ordered by `f_score`, where
///    `f(n) = g(n) + h(n)` — `g` is the best‑known cost from `start` to `n`
///    and `h` is the heuristic estimate from `n` to the goal.
/// 2. Maintain a `g_score` map tracking the cheapest path to each node
///    discovered so far.
/// 3. Maintain a `predecessor` map so the optimal path can be reconstructed
///    once the goal is reached.
/// 4. On each iteration, pop the node with the smallest `f_score`, check
///    whether it is the goal, and if not relax its outgoing edges — updating
///    `g_score` and `predecessor` whenever a cheaper route is found.
///
/// # Type Parameters
///
/// * `N` — the type of data attached to each node (payload)
/// * `E` — the type of data attached to each edge (payload)
///
/// # Parameters
///
/// * `graph` — the graph to search. Works with both directed and undirected
///   graphs.
/// * `start` — the node from which the search begins.
/// * `is_goal` — a predicate that receives the graph and a node and returns
///   `true` when that node satisfies the goal condition.
/// * `edge_cost` — a function that receives the graph and an edge index and
///   returns the non‑negative cost of traversing that edge.
/// * `heuristic` — a function that receives the graph and a node and returns
///   an estimate of the cheapest cost from that node to a goal. Must be
///   **admissible** (never overestimate) for optimality guarantees.
///
/// # Returns
///
/// * `Some((total_cost, path))` — `total_cost` is the sum of `edge_cost` values
///   along the optimal path, and `path` is an array of node indices from
///   `start` to the goal (both inclusive).
/// * `None` — no goal node is reachable from `start`.
///
/// # Complexity
///
/// * **Time:**  O((V + E) log V) — each vertex may be pushed onto the
///   priority queue once per incoming edge, and each push/pop costs O(log V).
/// * **Space:** O(V) — the priority queue, `g_score` map, `predecessor` map,
///   and closed set each hold at most V entries.
///
/// # Example
///
/// A simple three‑node graph where the direct edge is expensive and the
/// two‑hop route is cheaper. Using a zero heuristic reduces A* to plain
/// Dijkstra, which still finds the optimal path:
///
/// ```
/// let g = @graph.Graph::new()
/// let a = g.add_node("A")
/// let b = g.add_node("B")
/// let c = g.add_node("C")
/// g.add_edge(a, b, 10)
/// g.add_edge(b, c, 20)
/// g.add_edge(a, c, 100)
///
/// let result = @path.astar(
///   g,
///   a,
///   fn(graph, n) { n == c },            // goal when node == c
///   fn(graph, e) {
///     match graph.edge_weight(e) {
///       Some(w) => w
///       None => 0
///     }
///   },
///   fn(_graph, _n) { 0 },               // zero heuristic
/// )
///
/// match result {
///   Some((cost, path)) => {
///     assert_eq!(cost, 30)               // a→b (10) + b→c (20)
///     assert_eq!(path[0], a)
///     assert_eq!(path[1], b)
///     assert_eq!(path[2], c)
///   }
///   None => @test.fail()
/// }
/// ```
///
/// When a heuristic overestimates (e.g. a large constant), A* may return a
/// suboptimal path — the algorithm still terminates but optimality is not
/// guaranteed.
pub fn[N, E] astar(
  graph : @graph.Graph[N, E],
  start : @graph.NodeIndex,
  is_goal : (@graph.Graph[N, E], @graph.NodeIndex) -> Bool,
  edge_cost : (@graph.Graph[N, E], @graph.EdgeIndex) -> Int,
  heuristic : (@graph.Graph[N, E], @graph.NodeIndex) -> Int,
) -> (Int, Array[@graph.NodeIndex])? {
  // Priority queue stores (f_score, node) tuples.
  // MoonBit tuples compare lexicographically, so ordering is by f_score
  // first — exactly what a min‑heap ordered by f_score requires.
  let open_set : @priority_queue.PriorityQueue[(Int, @graph.NodeIndex)] = @priority_queue.PriorityQueue([],
  )

  // g_score[node] = best known cost from start to node.
  let g_score : @hashmap.HashMap[@graph.NodeIndex, Int] = @hashmap.HashMap([])

  // predecessor[node] = the node immediately before `node` on the
  // current best path from start.
  let predecessor : @hashmap.HashMap[@graph.NodeIndex, @graph.NodeIndex] = @hashmap.HashMap([],
  )

  // Nodes that have been popped from the open set and fully processed.
  let closed_set : @hashset.HashSet[@graph.NodeIndex] = @hashset.HashSet([])

  // Initialize the start node.
  g_score.set(start, 0)
  let f_start = heuristic(graph, start)
  open_set.push((f_start, start))

  while open_set.length() > 0 {
    match open_set.pop() {
      Some((_f_score, current)) => {
        // Skip stale entries — the same node may have been pushed
        // multiple times with different f_scores.  A popped entry is
        // stale when a cheaper path to `current` was discovered after
        // this entry was pushed.
        if closed_set.contains(current) {
          continue
        }

        let current_g = match g_score.get(current) {
          Some(c) => c
          None => continue
        }

        // Stale-entry guard: if the f_score stored in the PQ exceeds
        // the true f_score based on the current best g_score, then a
        // better path was found after this entry was enqueued.
        if _f_score > current_g + heuristic(graph, current) {
          continue
        }

        // Goal test — performed AFTER the stale-entry check so that
        // the first non-stale pop of the goal is guaranteed optimal
        // (assuming an admissible heuristic).
        if is_goal(graph, current) {
          let path = reconstruct_path(predecessor, start, current)
          return Some((current_g, path))
        }

        closed_set.add(current)

        // Relax every outgoing edge from `current`.
        for pair in graph.neighbors(current) {
          let neighbor = pair.0
          let edge = pair.1

          if closed_set.contains(neighbor) {
            continue
          }

          let tentative_g = current_g + edge_cost(graph, edge)

          let better = match g_score.get(neighbor) {
            Some(existing_g) => tentative_g < existing_g
            None => true
          }

          if better {
            g_score.set(neighbor, tentative_g)
            predecessor.set(neighbor, current)
            let f_score = tentative_g + heuristic(graph, neighbor)
            open_set.push((f_score, neighbor))
          }
        }
      }
      None => break
    }
  }

  // Open set exhausted — no goal is reachable from start.
  None
}

///|
/// Reconstructs the path from `start` to `goal` by following predecessor
/// links backward, then reversing the segment to obtain forward order.
///
/// # Parameters
///
/// * `predecessor` — a map from each node to its immediate predecessor on
///   the shortest‑path tree rooted at `start`.
/// * `start` — the origin node.
/// * `goal` — the target node (must be reachable from `start` via the
///   predecessor chain).
///
/// # Returns
///
/// An array of nodes ordered from `start` to `goal` (both inclusive).
fn reconstruct_path(
  predecessor : @hashmap.HashMap[@graph.NodeIndex, @graph.NodeIndex],
  start : @graph.NodeIndex,
  goal : @graph.NodeIndex,
) -> Array[@graph.NodeIndex] {
  let path : Array[@graph.NodeIndex] = []
  let mut current = goal
  path.push(current)
  while current != start {
    match predecessor.get(current) {
      Some(prev) => {
        path.push(prev)
        current = prev
      }
      None => break
    }
  }
  // The collected path is goal → … → start; reverse it.
  let result : Array[@graph.NodeIndex] = []
  let mut i = path.length()
  while i > 0 {
    i = i - 1
    result.push(path[i])
  }
  result
}
