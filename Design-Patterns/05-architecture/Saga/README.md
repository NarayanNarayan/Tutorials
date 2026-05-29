# Saga Pattern

## Intent

Manage distributed transactions as a sequence of local transactions with compensations.

## Problem / Solution

**Problem:** Two-phase commit does not scale across microservices.

**Solution:** Choreography or orchestration of steps; each step has compensating action on failure.

## Structure

```mermaid
classDiagram
    class Client
    class Saga
    Client --> Saga
```

## When to Use

Order fulfillment, booking, multi-service workflows.

## When Not to Use

Single-database ACID transactions.

## Relation to GoF

Chain of Responsibility for steps; Command with undo.

## Trade-offs

Complex failure handling; idempotency required; debugging.

## In the Wild

- **Temporal**: Durable workflow orchestration
- **Camunda**: BPMN saga orchestration
- **AWS Step Functions**: State machine sagas

## Run Examples

```bash
# Java
javac Saga.java && java Saga

# JavaScript
node Saga.js

# TypeScript
npx tsx Saga.ts

# C++
g++ -std=c++17 -o demo Saga.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=05-architecture/Saga/Saga.cs

# Go
go run Saga.go

# Python
python3 Saga.py
```

## Language Comparison

Orchestration (central coordinator) vs choreography (event-driven) trade-offs.
