# Map Reduce Pattern

## Intent

Process large datasets by map (transform) and reduce (aggregate) phases.

## Problem / Solution

**Problem:** Single-machine processing cannot handle massive data volumes.

**Solution:** Split data, map in parallel, shuffle, reduce to final result.

## Structure

```mermaid
classDiagram
    class Client
    class MapReduce
    Client --> MapReduce
```

## When to Use

Log analytics, word counts, batch ETL, distributed search indexes.

## When Not to Use

Low-latency single-record operations.

## Relation to GoF

Template Method for pipeline phases; Strategy for map/reduce functions.

## Trade-offs

Shuffle I/O cost; latency; not for iterative algorithms without frameworks.

## In the Wild

- **Hadoop**: Original MapReduce framework
- **Spark**: `map`/`reduceByKey` RDD operations
- **MongoDB**: Map-reduce aggregation
- **Java Streams**: Local parallel map-reduce

## Run Examples

```bash
# Java
javac MapReduce.java && java MapReduce

# JavaScript
node MapReduce.js

# TypeScript
npx tsx MapReduce.ts

# C++
g++ -std=c++17 -o demo MapReduce.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=06-concurrency/MapReduce/MapReduce.cs

# Go
go run MapReduce.go

# Python
python3 MapReduce.py
```

## Language Comparison

Spark generalizes beyond classic MapReduce with in-memory iterations.
