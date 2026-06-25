// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Dijkstra's shortest-path algorithm.

///|
/// Internal state stored in the priority queue.
///
/// Ordered by `dist` so that the min-heap pops the closest node first.
struct DijkstraState {
  node : @graph.NodeIndex
  dist : Int
} derive(Eq)

///|
/// Natural ordering by distance so the min-heap pops closest node first.
impl Compare for DijkstraState with fn compare(self, other) {
  self.dist.compare(other.dist)
}

///|
/// Runs Dijkstra's algorithm from `source`.
///
/// Returns a `HashMap` mapping each reachable node to its shortest
/// distance from `source`. Unreachable nodes are absent from the map.
///
/// # Parameters
///
/// * `graph` — the input graph (directed or undirected)
/// * `source` — the starting node
/// * `edge_cost` — function `(Graph[N,E], EdgeIndex) -> Int` returning
///   the non-negative cost of an edge. Use `@path.bellman_ford` if
///   negative costs are possible.
///
/// # Complexity
///
/// Time: O((V+E) log V), Space: O(V)
///
/// # Example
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
/// let dist = @path.dijkstra(g, a, fn(graph, e) {
///   match graph.edge_weight(e) {
///     Some(w) => w
///     None => 0
///   }
/// })
///
/// assert_eq!(dist.get(a), Some(0))
/// assert_eq!(dist.get(b), Some(10))
/// assert_eq!(dist.get(c), Some(30))
/// ```
pub fn[N, E] dijkstra(
  graph : @graph.Graph[N, E],
  source : @graph.NodeIndex,
  edge_cost : (@graph.Graph[N, E], @graph.EdgeIndex) -> Int,
) -> @hashmap.HashMap[@graph.NodeIndex, Int] {
  let dist : @hashmap.HashMap[@graph.NodeIndex, Int] = @hashmap.HashMap([])
  dist.set(source, 0)

  let pq : @priority_queue.PriorityQueue[DijkstraState] = @priority_queue.PriorityQueue([],
  )
  pq.push(DijkstraState::{ node: source, dist: 0 })

  while pq.length() > 0 {
    match pq.pop() {
      Some(state) => {
        let u = state.node
        let d = state.dist

        // Stale entry check
        match dist.get(u) {
          Some(best) => if d > best { continue }
          None => ()
        }

        // Relax outgoing edges
        for pair in graph.neighbors(u) {
          let v = pair.0
          let edge = pair.1
          let new_dist = d + edge_cost(graph, edge)

          let better = match dist.get(v) {
            Some(current) => new_dist < current
            None => true
          }

          if better {
            dist.set(v, new_dist)
            pq.push(DijkstraState::{ node: v, dist: new_dist })
          }
        }
      }
      None => break
    }
  }

  dist
}
