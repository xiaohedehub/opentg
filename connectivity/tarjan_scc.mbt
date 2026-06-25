// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

// Tarjan's Strongly Connected Components algorithm.
// Complexity: O(V + E)
//
// Imports (via moon.pkg.json or fully-qualified references):
//   @graph                          – Graph[N, E], NodeIndex, EdgeIndex
//   moonbitlang/core/array          – Array
//   moonbitlang/core/hashset        – (unused; O(1) membership via Bool array)

///|
/// Finds strongly connected components using Tarjan's algorithm.
///
/// Uses iterative DFS so that deep graphs do not overflow the call stack.
/// Flat arrays indexed by `NodeIndex.index` give O(1) access to discovery
/// time, lowlink, on-stack status, and neighbour-iteration progress.
///
/// # Returns
///
/// An array of SCCs in **reverse topological order** of the condensation DAG
/// (sink components appear first).
///
/// # Complexity
///
/// Time: O(V + E), Space: O(V + E)
///
/// # Example
///
/// ```
/// let g = @graph.Graph::new()
/// let a = g.add_node("A")
/// let b = g.add_node("B")
/// g.add_edge(a, b, ())
/// g.add_edge(b, a, ())
/// let sccs = @connectivity.tarjan_scc(g)
/// assert_eq!(sccs.length(), 1)
/// assert_eq!(sccs[0].length(), 2)
/// ```
pub fn[N, E] tarjan_scc(
  graph : @graph.Graph[N, E],
) -> Array[Array[@graph.NodeIndex]] {
  let nodes = graph.node_indices()
  if nodes.length() == 0 {
    return []
  }

  // Determine the largest NodeIndex to size our flat arrays.
  // Graph indices are dense (sequential allocation with slot reuse),
  // so max_idx is O(V).
  let size = graph.max_node_index()

  // ── Tarjan state (all indexed by NodeIndex.index) ──────────────
  let index : Array[Int] = Array::makei(size, fn(_) { -1 })
  let lowlink : Array[Int] = Array::makei(size, fn(_) { -1 })
  let on_stack : Array[Bool] = Array::makei(size, fn(_) { false })
  let neighbor_idx : Array[Int] = Array::makei(size, fn(_) { 0 })

  let scc_stack : Array[@graph.NodeIndex] = []
  let result : Array[Array[@graph.NodeIndex]] = []

  let mut next_index : Int = 0

  // Pre-compute neighbour lists so every frame can drive iteration by
  // integer index. Total size across all lists is O(E).
  let neighbors : Array[Array[(@graph.NodeIndex, @graph.EdgeIndex)]] = Array::makei(
    size,
    fn(_) { [] },
  )
  for node in nodes {
    neighbors[node.index] = graph.neighbors(node).collect()
  }

  // ── Outer loop: pick an unvisited root for each DFS tree ──────
  for node in nodes {
    if index[node.index] != -1 {
      // Already reached from a previous DFS root.
      continue
    }

    // Explicit DFS call stack storing only NodeIndex.
    // Per-node neighbour progress lives in `neighbor_idx`.
    let call_stack : Array[@graph.NodeIndex] = [node]

    while call_stack.length() > 0 {
      let v = call_stack[call_stack.length() - 1]
      let vi = v.index

      // First time we encounter v inside this DFS tree.
      if index[vi] == -1 {
        index[vi] = next_index
        lowlink[vi] = next_index
        next_index = next_index + 1
        scc_stack.push(v)
        on_stack[vi] = true
        neighbor_idx[vi] = 0
      }

      let nbrs = neighbors[vi]
      let ni = neighbor_idx[vi]

      if ni < nbrs.length() {
        // ── Process the next outgoing edge (v → w) ────────────
        let (w, _edge) = nbrs[ni]
        neighbor_idx[vi] = ni + 1

        if index[w.index] == -1 {
          // Tree edge: descend.
          call_stack.push(w)
        } else if on_stack[w.index] {
          // Back / cross edge inside the current SCC.
          if index[w.index] < lowlink[vi] {
            lowlink[vi] = index[w.index]
          }
        }
        // else: forward / cross edge to an already-finalised SCC → ignore.
      } else {
        // ── All neighbours processed → backtrack ──────────────
        call_stack.pop() |> ignore

        // Propagate lowlink to the DFS parent.
        if call_stack.length() > 0 {
          let parent = call_stack[call_stack.length() - 1]
          if lowlink[vi] < lowlink[parent.index] {
            lowlink[parent.index] = lowlink[vi]
          }
        }

        // Is v the root of an SCC?
        if lowlink[vi] == index[vi] {
          let scc : Array[@graph.NodeIndex] = []
          while scc_stack.length() > 0 {
            match scc_stack.pop() {
              Some(w) => {
                on_stack[w.index] = false
                scc.push(w)
                if w == v {
                  break
                }
              }
              None => break
            }
          }
          result.push(scc)
        }
      }
    }
  }

  result
}
