# Domain Model Pattern

## Intent

Use rich domain objects combining data and behavior reflecting business rules.

## Problem / Solution

**Problem:** Anemic models push logic into services, losing cohesion.

**Solution:** Entities and value objects encapsulate invariants and calculations.

## Structure

```mermaid
classDiagram
    class Client
    class DomainModel
    Client --> DomainModel
```

## When to Use

Complex business rules, DDD, long-lived core domain.

## When Not to Use

Simple CRUD with no business rules.

## Relation to GoF

Complements Strategy and State for domain behavior variants.

## Trade-offs

Learning curve; mapping rich objects to flat DB rows.

## In the Wild

- **Domain-Driven Design**: Eric Evans — conceptual foundation
- **Axon**: Aggregate roots in event-sourced domains
- **EventStore**: Domain events with rich aggregates

## Run Examples

```bash
# Java
javac DomainModel.java && java DomainModel

# JavaScript
node DomainModel.js

# TypeScript
npx tsx DomainModel.ts

# C++
g++ -std=c++17 -o demo DomainModel.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=04-enterprise/DomainModel/DomainModel.cs

# Go
go run DomainModel.go

# Python
python3 DomainModel.py
```

## Language Comparison

Java/C# use classes; Python dataclasses + methods work well for value objects.
