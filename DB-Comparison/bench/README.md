# Benchmark harness

The harness behind the *First-party measurement* section of
[07-performance](../07-performance.md). It compares **Neo4j** and **LadybugDB** on a
provably identical graph.

## What it measures

A deterministic synthetic graph: 20,000 nodes, 100,000 edges, out-degree exactly 5.
Node `i` links to `(i*7+1)`, `(i*13+5)`, `(i*29+11)`, `(i*31+17)`, `(i*37+23)`, all
mod 20,000. No randomness, so both engines hold the same graph and results can be
compared for equality as a correctness check.

Queries: 1- to 5-hop distinct-neighbour counts, one aggregation, one filtered join —
identical Cypher text in both engines.

## Prerequisites

Both tutorial containers running:

```bash
cd ../../Neo4j/00-setup     && docker compose up -d
cd ../../LadybugDB/00-setup && docker compose up -d
```

## Running it

```bash
./generate.sh     # write the CSVs and load both engines
./bench.sh        # run the queries, print CSV results
```

`bench.sh` prints `engine,query,result,ms`. Compare the `result` column across engines
first — if the answers differ, the timings are meaningless.

## Reading the results

Timings come from each engine's own instrumentation:

- **Neo4j** — `cypher-shell --format verbose` reports *"ready to start consuming query
  after X ms, results consumed after another Y ms"*. Reported figure is X + Y, which
  includes planning.
- **LadybugDB** — the shell reports `Time: X ms (compiling), Y ms (executing)`.
  Reported figure is X + Y, so the two are comparable.

Each query runs twice and the second, warm run is reported.

## Caveats

This is a **smoke-scale** measurement, not a benchmark suite. 20k nodes fits in memory
for both engines and out-degree 5 produces no join blow-up — the case where the
architectures are expected to converge. It deliberately does not test scale, high
fan-out, or concurrency. See the *What this measurement does not show* subsection in
[07-performance](../07-performance.md).

If the decision matters, replace the generator with your own degree distribution and the
queries with your own.
