// Copyright 2026 International Digital Economy Academy
// Copyright 2026 hym
// SPDX-License-Identifier: Apache-2.0

/// Error types used across the graph library.

///|
/// Returned when a cycle is detected in a directed graph
/// where an acyclic graph is required (e.g., topological sort).
pub(all) struct Cycle {
  /// A node that participates in the detected cycle.
  node : @graph.NodeIndex
} derive(Eq, Debug)

///|
/// Creates a Cycle error at the given node.
pub fn Cycle::new(node : @graph.NodeIndex) -> Cycle {
  Cycle::{ node, }
}

///|
/// Returned when a negative-weight cycle is detected
/// (e.g., by Bellman-Ford or Floyd-Warshall).
pub(all) struct NegativeCycle {
  /// A node that is reachable from or part of the negative cycle.
  node : @graph.NodeIndex
} derive(Eq, Debug)

///|
/// Creates a NegativeCycle error at the given node.
pub fn NegativeCycle::new(node : @graph.NodeIndex) -> NegativeCycle {
  NegativeCycle::{ node, }
}

///|
/// Returned when an algorithm requires a directed graph but
/// an undirected graph was provided.
pub(all) struct DirectedGraphNotSupported {} derive(Eq, Debug)

///|
/// Creates a DirectedGraphNotSupported error.
pub fn DirectedGraphNotSupported::new() -> DirectedGraphNotSupported {
  DirectedGraphNotSupported::{  }
}

///|
/// Returned when an algorithm requires an undirected graph but
/// a directed graph was provided.
pub(all) struct UndirectedGraphNotSupported {} derive(Eq, Debug)

///|
/// Creates an UndirectedGraphNotSupported error.
pub fn UndirectedGraphNotSupported::new() -> UndirectedGraphNotSupported {
  UndirectedGraphNotSupported::{  }
}

///|
/// Error type for topological sort — either the graph is not
/// directed, or it contains a cycle.
pub(all) enum ToposortError {
  NotDirected
  HasCycle(@graph.NodeIndex)
} derive(Eq, Debug)
