# Event Sourcing Pattern

## Intent

Persist state as a sequence of events rather than current snapshot only.

## Problem / Solution

**Problem:** Audit, replay, and temporal queries need history not just latest state.

**Solution:** Append events to store; rebuild aggregate state by replaying.

## Structure

```mermaid
classDiagram
    class Client
    class EventSourcing
    Client --> EventSourcing
```

## When to Use

Financial ledgers, audit trails, collaborative editing.

## When Not to Use

Simple CRUD without history requirements.

## Relation to GoF

Memento chain; Command objects become events.

## Trade-offs

Schema migration on events; snapshot strategy; learning curve.

## In the Wild

- **EventStoreDB**: Event-native database
- **Axon**: Aggregates + event store
- **Marten**: .NET document + event store

## Run Examples

```bash
# Java
javac EventSourcing.java && java EventSourcing

# JavaScript
node EventSourcing.js

# TypeScript
npx tsx EventSourcing.ts

# C++
g++ -std=c++17 -o demo EventSourcing.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=05-architecture/EventSourcing/EventSourcing.cs

# Go
go run EventSourcing.go

# Python
python3 EventSourcing.py
```

## Language Comparison

Snapshot + event log hybrid is common for performance.
