# Half Sync Half Async Pattern

## Intent

Sync layer accepts requests; async layer processes them to simplify programming model.

## Problem / Solution

**Problem:** Full async code is hard; full sync does not scale.

**Solution:** Sync front-end enqueues to async back-end; completion callbacks or futures return.

## Structure

```mermaid
classDiagram
    class Client
    class HalfSyncHalfAsync
    Client --> HalfSyncHalfAsync
```

## When to Use

Web servers, GUI apps, telecom systems.

## When Not to Use

Uniform async stack (Node.js) where sync layer unnecessary.

## Relation to GoF

Active Object + Thread Pool; layers like Half-Sync/Half-Async POSA.

## Trade-offs

Queue boundary tuning; backpressure between layers.

## In the Wild

- **Tomcat**: Connector (sync) + worker pool (async processing)
- **Netty**: Boss event loop + worker event loops
- **GUI toolkits**: UI thread sync + background async

## Run Examples

```bash
# Java
javac HalfSyncHalfAsync.java && java HalfSyncHalfAsync

# JavaScript
node HalfSyncHalfAsync.js

# TypeScript
npx tsx HalfSyncHalfAsync.ts

# C++
g++ -std=c++17 -o demo HalfSyncHalfAsync.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=11-posa/HalfSyncHalfAsync/HalfSyncHalfAsync.cs

# Go
go run HalfSyncHalfAsync.go

# Python
python3 HalfSyncHalfAsync.py
```

## Language Comparison

HS/HA separates programming models; Reactor unifies in one loop.
