# Null Object Pattern

## Intent

Use a no-op object instead of null checks.

## Problem / Solution

**Problem:** Null reference errors and scattered `if (x != null)` guards.

**Solution:** NullObject implements interface with empty behavior.

## Structure

```mermaid
classDiagram
    class Client
    class NullObject
    Client --> NullObject
```

## When to Use

Optional collaborators, default strategies, logging no-ops.

## When Not to Use

When absence vs empty behavior must be distinguished.

## Relation to GoF

Special case of Strategy with empty implementation.

## Trade-offs

Hides missing data bugs; may violate Liskov if not truly substitutable.

## In the Wild

- **Java**: `Collections.emptyList()` null object collections
- **Optional**: Different approach — explicit absence
- **DevNull**: Unix null object for output

## Run Examples

```bash
# Java
javac NullObject.java && java NullObject

# JavaScript
node NullObject.js

# TypeScript
npx tsx NullObject.ts

# C++
g++ -std=c++17 -o demo NullObject.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=09-grasp-and-oop/NullObject/NullObject.cs

# Go
go run NullObject.go

# Python
python3 NullObject.py
```

## Language Comparison

Optional/Maybe vs Null Object: explicit absence vs always-valid reference.
