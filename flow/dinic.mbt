// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Dinic's max flow algorithm. Complexity: O(V^2 * E)

///|
/// Helper: get (target_node_index, capacity) from edge index.
fn edge_cap_info(
  e_idx : Int,
  fwd_cap : Array[Int],
  rev_cap : Array[Int],
  edge_src : Array[@graph.NodeIndex],
  edge_dst : Array[@graph.NodeIndex],
) -> (Int, Int) {
  if e_idx >= 0 {
    (edge_dst[e_idx].index, fwd_cap[e_idx])
  } else {
    let ei = -(e_idx + 1)
    (edge_src[ei].index, rev_cap[ei])
  }
}

///|
/// Computes max flow using Dinic's algorithm.
///
/// Uses level graph + blocking flow for efficiency.
pub fn[N, E] dinic(
  graph : @graph.Graph[N, E],
  source : @graph.NodeIndex,
  sink : @graph.NodeIndex,
  capacity : (@graph.Graph[N, E], @graph.EdgeIndex) -> Int,
) -> (Int, Array[Int]) {
  let edges = graph.edge_indices()
  let m = edges.length()
  if m == 0 {
    return (0, [])
  }

  let size = graph.max_node_index()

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

  let node_adj : Array[Array[Int]] = Array::makei(size, fn(_) { [] })
  for edge in edges {
    let idx = edge.index
    node_adj[edge_src[idx].index].push(idx)
    node_adj[edge_dst[idx].index].push(-(idx + 1))
  }

  let mut flow : Int = 0
  let edge_flow : Array[Int] = Array::makei(m, fn(_) { 0 })
  let level : Array[Int] = Array::makei(size, fn(_) { -1 })
  let ptr : Array[Int] = Array::makei(size, fn(_) { 0 })

  while true {
    // BFS to build level graph
    for i in 0..<level.length() {
      level[i] = -1
    }
    let queue : @deque.Deque[@graph.NodeIndex] = @deque.Deque([])
    queue.push_back(source)
    level[source.index] = 0

    while queue.length() > 0 {
      match queue.pop_front() {
        Some(u) =>
          for e_idx in node_adj[u.index] {
            let (v_idx, cap) = edge_cap_info(
              e_idx, fwd_cap, rev_cap, edge_src, edge_dst,
            )
            if cap > 0 && level[v_idx] == -1 {
              level[v_idx] = level[u.index] + 1
              queue.push_back(@graph.NodeIndex::{ index: v_idx })
            }
          }
        None => break
      }
    }

    if level[sink.index] == -1 {
      break
    }

    // Reset pointers
    for i in 0..<ptr.length() {
      ptr[i] = 0
    }

    // DFS for blocking flow
    while true {
      let pushed = dfs_blocking(
        source, 2147483647, sink, fwd_cap, rev_cap, edge_flow, edge_src, edge_dst,
        node_adj, level, ptr,
      )
      if pushed == 0 {
        break
      }
      flow += pushed
    }
  }

  (flow, edge_flow)
}

///|
fn dfs_blocking(
  u : @graph.NodeIndex,
  pushed : Int,
  sink : @graph.NodeIndex,
  fwd_cap : Array[Int],
  rev_cap : Array[Int],
  edge_flow : Array[Int],
  edge_src : Array[@graph.NodeIndex],
  edge_dst : Array[@graph.NodeIndex],
  node_adj : Array[Array[Int]],
  level : Array[Int],
  ptr : Array[Int],
) -> Int {
  if u == sink {
    return pushed
  }
  let mut remaining = pushed
  while ptr[u.index] < node_adj[u.index].length() && remaining > 0 {
    let e_idx = node_adj[u.index][ptr[u.index]]
    let (v_idx, cap_val) = edge_cap_info(
      e_idx, fwd_cap, rev_cap, edge_src, edge_dst,
    )
    if cap_val > 0 && level[v_idx] == level[u.index] + 1 {
      let sent = if remaining < cap_val { remaining } else { cap_val }
      let tr = dfs_blocking(
        @graph.NodeIndex::{ index: v_idx },
        sent,
        sink,
        fwd_cap,
        rev_cap,
        edge_flow,
        edge_src,
        edge_dst,
        node_adj,
        level,
        ptr,
      )
      if tr == 0 {
        ptr[u.index] = ptr[u.index] + 1
      } else {
        if e_idx >= 0 {
          fwd_cap[e_idx] = fwd_cap[e_idx] - tr
          rev_cap[e_idx] = rev_cap[e_idx] + tr
          edge_flow[e_idx] = edge_flow[e_idx] + tr
        } else {
          let ei = -(e_idx + 1)
          fwd_cap[ei] = fwd_cap[ei] + tr
          rev_cap[ei] = rev_cap[ei] - tr
          edge_flow[ei] = edge_flow[ei] - tr
        }
        remaining = remaining - tr
      }
    } else {
      ptr[u.index] = ptr[u.index] + 1
    }
  }
  pushed - remaining
}
