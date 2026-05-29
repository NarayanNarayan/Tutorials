# Layered Architecture Pattern

## Intent

Organize code into horizontal layers with strict dependency direction.

## Problem / Solution

**Problem:** Spaghetti dependencies across UI, business, and data access.

**Solution:** Presentation → Business → Persistence → Database; each layer uses only lower layers.

## Structure

```mermaid
classDiagram
    class Client
    class LayeredArchitecture
    Client --> LayeredArchitecture
```

## When to Use

Enterprise monoliths, team separation by layer.

## When Not to Use

Cross-cutting features that violate layer boundaries.

## Relation to GoF

Facade at layer boundaries; layers as subsystems.

## Trade-offs

Layer bypass antipattern; can become distributed monolith.

## In the Wild

- **Java EE**: Web → EJB → DAO layers
- **Clean Architecture**: Evolution with dependency inversion
- **OSI model**: Analogous network layering

## Run Examples

```bash
# Java
javac LayeredArchitecture.java && java LayeredArchitecture

# JavaScript
node LayeredArchitecture.js

# TypeScript
npx tsx LayeredArchitecture.ts

# C++
g++ -std=c++17 -o demo LayeredArchitecture.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=05-architecture/LayeredArchitecture/LayeredArchitecture.cs

# Go
go run LayeredArchitecture.go

# Python
python3 LayeredArchitecture.py
```

## Language Comparison

Layers are physical; hexagonal/clean focus on ports regardless of layer count.
