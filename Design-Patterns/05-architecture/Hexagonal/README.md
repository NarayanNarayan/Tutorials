# Hexagonal Pattern

## Intent

Isolate core application logic from external systems via ports and adapters.

## Problem / Solution

**Problem:** Business logic depends on frameworks, DB drivers, and HTTP details.

**Solution:** Core defines ports (interfaces); adapters implement infrastructure.

## Structure

```mermaid
classDiagram
    class Client
    class Hexagonal
    Client --> Hexagonal
```

## When to Use

Testable cores, swappable infrastructure, microservice boundaries.

## When Not to Use

Throwaway prototypes with one integration.

## Relation to GoF

Bridge + Adapter; Dependency Inversion Principle.

## Trade-offs

More interfaces and wiring; overkill for CRUD.

## In the Wild

- **Spring Boot**: Ports as interfaces, adapters as `@Component`
- **NestJS**: Modules with providers/adapters
- **go-hexagonal**: Community sample layouts

## Run Examples

```bash
# Java
javac Hexagonal.java && java Hexagonal

# JavaScript
node Hexagonal.js

# TypeScript
npx tsx Hexagonal.ts

# C++
g++ -std=c++17 -o demo Hexagonal.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=05-architecture/Hexagonal/Hexagonal.cs

# Go
go run Hexagonal.go

# Python
python3 Hexagonal.py
```

## Language Comparison

Same idea as Clean Architecture with emphasis on symmetry of inbound/outbound ports.
