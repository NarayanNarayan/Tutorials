# Identity Map Pattern

## Intent

Ensure each object loads only once per session by keeping a map of IDs to instances.

## Problem / Solution

**Problem:** Loading the same row twice yields inconsistent in-memory copies.

**Solution:** Identity map caches loaded entities keyed by primary key.

## Structure

```mermaid
classDiagram
    class Client
    class IdentityMap
    Client --> IdentityMap
```

## When to Use

ORM sessions, Unit of Work, graph navigation.

## When Not to Use

Stateless read-only APIs or immutable DTO responses.

## Relation to GoF

Flyweight-like sharing of entity instances; part of Unit of Work.

## Trade-offs

Memory growth in long sessions; stale data if concurrent updates.

## In the Wild

- **Hibernate**: First-level session cache
- **Entity Framework**: Identity resolution in context
- **Doctrine**: Unit of Work identity map

## Run Examples

```bash
# Java
javac IdentityMap.java && java IdentityMap

# JavaScript
node IdentityMap.js

# TypeScript
npx tsx IdentityMap.ts

# C++
g++ -std=c++17 -o demo IdentityMap.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=04-enterprise/IdentityMap/IdentityMap.cs

# Go
go run IdentityMap.go

# Python
python3 IdentityMap.py
```

## Language Comparison

First-level cache in ORMs is Identity Map in practice.
