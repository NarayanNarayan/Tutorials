# CQRS Pattern

## Intent

Separate read models (queries) from write models (commands).

## Problem / Solution

**Problem:** One model serves both complex writes and varied read projections poorly.

**Solution:** Command side validates and persists; Query side uses optimized read stores.

## Structure

```mermaid
classDiagram
    class Client
    class CQRS
    Client --> CQRS
```

## When to Use

Different read/write scaling, complex domains, event sourcing companion.

## When Not to Use

Simple CRUD with identical read/write shapes.

## Relation to GoF

Command pattern for writes; Query objects for reads.

## Trade-offs

Eventual read consistency; duplicated models; sync complexity.

## In the Wild

- **MediatR**: .NET command/query dispatch
- **Axon Framework**: CQRS + event sourcing
- **EventStoreDB**: Stream-based CQRS

## Run Examples

```bash
# Java
javac CQRS.java && java CQRS

# JavaScript
node CQRS.js

# TypeScript
npx tsx CQRS.ts

# C++
g++ -std=c++17 -o demo CQRS.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=05-architecture/CQRS/CQRS.cs

# Go
go run CQRS.go

# Python
python3 CQRS.py
```

## Language Comparison

CQRS without Event Sourcing is simpler; together they enable full audit replay.
