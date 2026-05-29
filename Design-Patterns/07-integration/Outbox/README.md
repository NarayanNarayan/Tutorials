# Outbox Pattern

## Intent

Reliably publish events by writing them to an outbox table in the same DB transaction.

## Problem / Solution

**Problem:** Dual writes (DB + message broker) can leave inconsistent state.

**Solution:** Transaction writes business data + outbox row; separate poller publishes to broker.

## Structure

```mermaid
classDiagram
    class Client
    class Outbox
    Client --> Outbox
```

## When to Use

Transactional messaging, microservice event publishing.

## When Not to Use

Eventual consistency acceptable with idempotent consumers only (still risky).

## Relation to GoF

Transaction Script + Observer for async publish.

## Trade-offs

Polling lag; outbox table growth; exactly-once illusion (at-least-once + idempotency).

## In the Wild

- **Debezium**: CDC from outbox table
- **MassTransit**: Entity Framework outbox
- **Eventuate Tram**: Transactional outbox framework

## Run Examples

```bash
# Java
javac Outbox.java && java Outbox

# JavaScript
node Outbox.js

# TypeScript
npx tsx Outbox.ts

# C++
g++ -std=c++17 -o demo Outbox.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=07-integration/Outbox/Outbox.cs

# Go
go run Outbox.go

# Python
python3 Outbox.py
```

## Language Comparison

Outbox vs dual-write: outbox guarantees atomic DB + intent to publish.
