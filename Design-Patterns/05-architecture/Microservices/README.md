# Microservices Pattern

## Intent

Structure an application as a collection of loosely coupled, independently deployable services.

## Problem / Solution

**Problem:** Monolith scaling and team coordination bottlenecks.

**Solution:** Bounded contexts as services with own data and APIs.

## Structure

```mermaid
classDiagram
    class Client
    class Microservices
    Client --> Microservices
```

## When to Use

Large teams, independent scaling, polyglot needs.

## When Not to Use

Small teams, unclear boundaries, distributed system inexperience.

## Relation to GoF

Facade (API Gateway), Broker, Saga for distributed transactions.

## Trade-offs

Network latency, ops complexity, eventual consistency.

## In the Wild

- **Kubernetes**: Service orchestration
- **Spring Cloud**: Service discovery, config
- **Istio**: Service mesh
- **Docker Compose**: Local multi-service dev

## Run Examples

```bash
# Java
javac Microservices.java && java Microservices

# JavaScript
node Microservices.js

# TypeScript
npx tsx Microservices.ts

# C++
g++ -std=c++17 -o demo Microservices.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=05-architecture/Microservices/Microservices.cs

# Go
go run Microservices.go

# Python
python3 Microservices.py
```

## Language Comparison

Start modular monolith; extract services when boundaries are clear.
