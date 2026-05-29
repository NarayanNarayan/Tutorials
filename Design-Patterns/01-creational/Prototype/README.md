# Prototype Pattern

## Intent

Create new objects by copying an existing instance (prototype).

## Problem / Solution

**Problem:** Object creation is expensive or configuration is complex to repeat.

**Solution:** Clone method copies state; client uses prototype registry.

## Structure

```mermaid
classDiagram
    class Client
    class Prototype
    Client --> Prototype
```

## When to Use

Document templates, game entity spawning, deep-copy configs.

## When Not to Use

Shallow copy causes shared-mutable-state bugs.

## In the Wild

- **Java**: `Cloneable` / copy constructors
- **JavaScript**: `structuredClone()`, `Object.create()`
- **C#**: `MemberwiseClone()`, `ICloneable`
- **Python**: `copy.copy()` / `copy.deepcopy()`

## Run Examples

```bash
# Java
javac Prototype.java && java Prototype

# JavaScript
node Prototype.js

# TypeScript
npx tsx Prototype.ts

# C++
g++ -std=c++17 -o demo Prototype.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=01-creational/Prototype/Prototype.cs

# Go
go run Prototype.go

# Python
python3 Prototype.py
```

## Language Comparison

JavaScript prototypal inheritance is a language feature, not this pattern.
