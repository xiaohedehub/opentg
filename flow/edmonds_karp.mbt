// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Edmonds-Karp max flow algorithm.
//
// Complexity: O(V * E^2) — at most O(V·E) BFS augmentations, each O(E).

///|
/// Resolves a residual-edge index to `(target_node_index, residual_capacity)`.
///
/// Positive indices refer to forward original edges.
/// Negative indices (encoded as `-(original_edge_index + 1)`) refer to
/// their reverse counterparts, representing undo capacity.
fn residual_info(
  e_idx : Int,
  fwd_cap : Array[Int],
  rev_cap : Array[Int],
  edge_src : Array[@graph.NodeIndex],
  edge_dst : Array[@graph.NodeIndex],
) -> (Int, Int) {
  if e_idx >= 0 {
    (edge_dst[e_idx].index, fwd_cap[e_idx])
  } else {
    let orig = -(e_idx + 1)
    (edge_src[orig].index, rev_cap[orig])
  }
}

///|
/// Augments flow along the BFS-discovered path by the bottleneck amount.
///
/// Updates `fwd_cap`, `rev_cap`, and `edge_flow` in place and returns
/// the amount of flow that was pushed.
fn augment(
  parent : Array[Int],
  fwd_cap : Array[Int],
  rev_cap : Array[Int],
  edge_flow : Array[Int],
  edge_src : Array[@graph.NodeIndex],
  edge_dst : Array[@graph.NodeIndex],
  source : @graph.NodeIndex,
  sink : @graph.NodeIndex,
) -> Int {
  // ---- 1. Find bottleneck capacity along the augmenting path -----------
  let mut push = 2147483647
  let mut cur = sink
  while cur != source {
    let e_idx = parent[cur.index]
    let (_, cap) = residual_info(e_idx, fwd_cap, rev_cap, edge_src, edge_dst)
    if cap < push {
      push = cap
    }
    // Walk to the predecessor node
    cur = if e_idx >= 0 { edge_src[e_idx] } else { edge_dst[-(e_idx + 1)] }
  }

  // ---- 2. Apply the flow along the path --------------------------------
  cur = sink
  while cur != source {
    let e_idx = parent[cur.index]
    if e_idx >= 0 {
      // Forward original edge: consume residual capacity, add reverse capacity
      fwd_cap[e_idx] -= push
      rev_cap[e_idx] += push
      edge_flow[e_idx] += push
      cur = edge_src[e_idx]
    } else {
      // Reverse edge: cancel previously pushed flow
      let orig = -(e_idx + 1)
      fwd_cap[orig] += push
      rev_cap[orig] -= push
      edge_flow[orig] -= push
      cur = edge_dst[orig]
    }
  }
  push
}

///|
/// Computes the maximum flow from `source` to `sink` using the
/// Edmonds-Karp algorithm.
///
/// Each BFS finds a shortest augmenting path; flow is pushed until no
/// source-to-sink path with positive residual capacity remains.
///
/// # Parameters
///
/// * `graph`    — the input graph (directed)
/// * `source`   — the source node
/// * `sink`     — the sink node
/// * `capacity` — a function `(Graph[N,E], EdgeIndex) -> Int` that returns
///                the capacity of a given edge
///
/// # Returns
///
/// `(max_flow_value, per_edge_flow_array)`
///
/// The flow array is indexed by `EdgeIndex.index` (0 for edges that
/// carry no flow).
///
/// # Complexity
///
/// **O(V·E²)** — up to O(V·E) augmentations, each BFS costs O(E).
pub fn[N, E] edmonds_karp(
  graph : @graph.Graph[N, E],
  source : @graph.NodeIndex,
  sink : @graph.NodeIndex,
  capacity : (@graph.Graph[N, E], @graph.EdgeIndex) -> Int,
) -> (Int, Array[Int]) {
  let edges = graph.edge_indices()
  let m = edges.length()
  if m == 0 || source == sink {
    return (0, Array::makei(m, fn(_) { 0 }))
  }

  // ---- Determine the number of node-index slots ------------------------
  // Node indices may be non-contiguous (holes from removals),
  // so we scan for the maximum index.
  let size = graph.max_node_index()

  // ---- Build residual-capacity arrays and topology ---------------------
  let fwd_cap : Array[Int] = Array::makei(m, fn(_) { 0 })
  let rev_cap : Array[Int] = Array::makei(m, fn(_) { 0 })
  let edge_src : Array[@graph.NodeIndex] = Array::makei(m, fn(_) { source })
  let edge_dst : Array[@graph.NodeIndex] = Array::makei(m, fn(_) { source })

  for edge in edges {
    let idx = edge.index
    edge_src[idx] = match graph.edge_source(edge) {
      Some(s) => s
      None => source
    }
    edge_dst[idx] = match graph.edge_target(edge) {
      Some(t) => t
      None => source
    }
    fwd_cap[idx] = capacity(graph, edge)
    rev_cap[idx] = 0
  }

  // ---- Residual adjacency -------------------------------------------------
  // Each original edge `i` contributes two entries:
  //   - forward:  node_adj[src]  += i        (positive index)
  //   - reverse:  node_adj[dst]  += -(i + 1)  (negative encoded index)
  let node_adj : Array[Array[Int]] = Array::makei(size, fn(_) { [] })
  for edge in edges {
    let idx = edge.index
    node_adj[edge_src[idx].index].push(idx)
    node_adj[edge_dst[idx].index].push(-(idx + 1))
  }

  // ---- Edmonds-Karp main loop ------------------------------------------
  let mut flow : Int = 0
  let edge_flow : Array[Int] = Array::makei(m, fn(_) { 0 })

  while true {
    // -- BFS: find a shortest augmenting path ----------------------------
    let parent : Array[Int] = Array::makei(size, fn(_) { -1 })
    let queue : @deque.Deque[@graph.NodeIndex] = @deque.Deque([])
    queue.push_back(source)
    parent[source.index] = -2 // mark source as visited (sentinel)

    let mut found = false
    while !queue.is_empty() && !found {
      match queue.pop_front() {
        Some(u) => {
          if u == sink {
            found = true
            break
          }
          for e_idx in node_adj[u.index] {
            let (v_idx, cap) = residual_info(
              e_idx, fwd_cap, rev_cap, edge_src, edge_dst,
            )
            if cap > 0 && parent[v_idx] == -1 {
              parent[v_idx] = e_idx
              queue.push_back(@graph.NodeIndex::{ index: v_idx })
            }
          }
        }
        None => ()
      }
    }

    if !found {
      break
    }

    // -- Augment flow along the discovered path --------------------------
    flow += augment(
      parent, fwd_cap, rev_cap, edge_flow, edge_src, edge_dst, source, sink,
    )
  }

  (flow, edge_flow)
}
