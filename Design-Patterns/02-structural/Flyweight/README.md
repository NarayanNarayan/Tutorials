# Flyweight Pattern

## Intent

Share intrinsic state among many fine-grained objects to save memory.

## Problem / Solution

**Problem:** Thousands of similar objects duplicate immutable data.

**Solution:** Factory/cache returns shared flyweight; extrinsic state passed in.

## Structure

```mermaid
classDiagram
    class Client
    class Flyweight
    Client --> Flyweight
```

## When to Use

Text glyphs, game tiles, CSS classes, string interning.

## When Not to Use

Objects are mostly unique mutable state.

## In the Wild

- **Java**: String intern pool, `Integer.valueOf` cache
- **Games**: Tile/sprite pools in engines
- **CSS**: Shared class definitions across elements

## Run Examples

```bash
# Java
javac Flyweight.java && java Flyweight

# JavaScript
node Flyweight.js

# TypeScript
npx tsx Flyweight.ts

# C++
g++ -std=c++17 -o demo Flyweight.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=02-structural/Flyweight/Flyweight.cs

# Go
go run Flyweight.go

# Python
python3 Flyweight.py
```

## Language Comparison

Separate intrinsic (shared) from extrinsic (context) state carefully.
