# Iterator Pattern

## Intent

Provide sequential access to elements without exposing internal structure.

## Problem / Solution

**Problem:** Clients should not depend on collection representation.

**Solution:** Iterator interface with `next`/`hasNext` (or language iterators).

## Structure

```mermaid
classDiagram
    class Client
    class Iterator
    Client --> Iterator
```

## When to Use

Custom collections, lazy sequences, tree traversal.

## When Not to Use

Language already provides iterators for your collection.

## In the Wild

- **C++**: STL iterators (`begin`/`end`)
- **Java**: `Iterable`, `Iterator`
- **Python**: `__iter__` / `__next__` protocol
- **C#**: `IEnumerable<T>`

## Run Examples

```bash
# Java
javac Iterator.java && java Iterator

# JavaScript
node Iterator.js

# TypeScript
npx tsx Iterator.ts

# C++
g++ -std=c++17 -o demo Iterator.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=03-behavioral/Iterator/Iterator.cs

# Go
go run Iterator.go

# Python
python3 Iterator.py
```

## Language Comparison

Most modern languages bake iterators into syntax (`for`-`of`, `for`-`in`).
