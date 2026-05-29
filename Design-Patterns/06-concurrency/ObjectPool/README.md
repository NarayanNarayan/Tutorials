# Object Pool Pattern

## Intent

Reuse expensive objects instead of creating and destroying them repeatedly.

## Problem / Solution

**Problem:** DB connections, threads, and buffers are costly to allocate.

**Solution:** Pool maintains available objects; borrow on use, return when done.

## Structure

```mermaid
classDiagram
    class Client
    class ObjectPool
    Client --> ObjectPool
```

## When to Use

Connection pools, socket pools, game entity pools.

## When Not to Use

Cheap object allocation (plain POJOs).

## Relation to GoF

Flyweight for expensive objects; differs by mutable checkout.

## Trade-offs

Pool sizing; stale objects; leak if not returned.

## In the Wild

- **HikariCP**: JDBC connection pool
- **Apache Commons Pool**: Generic object pooling
- **database/sql**: Go connection pool built-in
- **Unity**: GameObject pooling

## Run Examples

```bash
# Java
javac ObjectPool.java && java ObjectPool

# JavaScript
node ObjectPool.js

# TypeScript
npx tsx ObjectPool.ts

# C++
g++ -std=c++17 -o demo ObjectPool.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=06-concurrency/ObjectPool/ObjectPool.cs

# Go
go run ObjectPool.go

# Python
python3 ObjectPool.py
```

## Language Comparison

Pool size = bulkhead for expensive resources.
