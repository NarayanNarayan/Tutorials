# Bulkhead Pattern

## Intent

Isolate resources so failure in one pool does not exhaust all resources.

## Problem / Solution

**Problem:** One slow dependency consumes all threads/connections.

**Solution:** Separate thread pools, connection limits, or queues per dependency.

## Structure

```mermaid
classDiagram
    class Client
    class Bulkhead
    Client --> Bulkhead
```

## When to Use

Multi-tenant systems, mixed criticality workloads.

## When Not to Use

Single dependency systems with ample resources.

## Relation to GoF

Complements Circuit Breaker; object pool per partition.

## Trade-offs

Under-utilized resources; sizing pools is hard.

## In the Wild

- **Resilience4j**: Bulkhead isolation
- **Hystrix**: Thread pool per command group
- **Java**: Separate `ExecutorService` per subsystem

## Run Examples

```bash
# Java
javac Bulkhead.java && java Bulkhead

# JavaScript
node Bulkhead.js

# TypeScript
npx tsx Bulkhead.ts

# C++
g++ -std=c++17 -o demo Bulkhead.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=05-architecture/Bulkhead/Bulkhead.cs

# Go
go run Bulkhead.go

# Python
python3 Bulkhead.py
```

## Language Comparison

Named after ship compartments — contain flooding to one section.
