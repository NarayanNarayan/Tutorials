# Specification Pattern

## Intent

Encapsulate business rules as composable predicate objects.

## Problem / Solution

**Problem:** Validation logic scattered and duplicated across layers.

**Solution:** Specification `isSatisfiedBy(entity)`; compose with AND/OR/NOT.

## Structure

```mermaid
classDiagram
    class Client
    class Specification
    Client --> Specification
```

## When to Use

Complex eligibility rules, filtering, validation pipelines.

## When Not to Use

Single simple validation — inline check suffices.

## Relation to GoF

Strategy for rules; Composite for AND/OR composition.

## Trade-offs

Object proliferation; may mirror SQL poorly.

## In the Wild

- **Java**: Custom specification interfaces in DDD projects
- **C#**: Specification pattern in Pluralsight DDD courses
- **Python**: Predicate functions often replace formal spec objects

## Run Examples

```bash
# Java
javac Specification.java && java Specification

# JavaScript
node Specification.js

# TypeScript
npx tsx Specification.ts

# C++
g++ -std=c++17 -o demo Specification.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=09-grasp-and-oop/Specification/Specification.cs

# Go
go run Specification.go

# Python
python3 Specification.py
```

## Language Comparison

Functional languages use predicate composition; OOP uses Specification objects.
