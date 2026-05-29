# Anti Corruption Layer Pattern

## Intent

Translate between legacy/external models and your domain model.

## Problem / Solution

**Problem:** Integrating with legacy systems corrupts domain language and boundaries.

**Solution:** ACL translates DTOs/API responses into domain objects at the boundary.

## Structure

```mermaid
classDiagram
    class Client
    class AntiCorruptionLayer
    Client --> AntiCorruptionLayer
```

## When to Use

Legacy migration, third-party APIs, bounded context integration.

## When Not to Use

Greenfield integration with matching domain models.

## Relation to GoF

Adapter + Facade at context boundary.

## Trade-offs

Translation maintenance; can hide useful legacy semantics.

## In the Wild

- **DDD**: Eric Evans — ACL concept
- **Apache Camel**: Route transformers
- **GraphQL**: Resolver as ACL layer

## Run Examples

```bash
# Java
javac AntiCorruptionLayer.java && java AntiCorruptionLayer

# JavaScript
node AntiCorruptionLayer.js

# TypeScript
npx tsx AntiCorruptionLayer.ts

# C++
g++ -std=c++17 -o demo AntiCorruptionLayer.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=07-integration/AntiCorruptionLayer/AntiCorruptionLayer.cs

# Go
go run AntiCorruptionLayer.go

# Python
python3 AntiCorruptionLayer.py
```

## Language Comparison

ACL is strategic (context boundary); Adapter is tactical (class level).
