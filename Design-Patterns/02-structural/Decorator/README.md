# Decorator Pattern

## Intent

Attach additional responsibilities to objects dynamically.

## Problem / Solution

**Problem:** Subclass explosion for every feature combination.

**Solution:** Wrapper implements same interface; forwards calls adding behavior.

## Structure

```mermaid
classDiagram
    class Client
    class Decorator
    Client --> Decorator
```

## When to Use

I/O streams, middleware, logging/retry/caching layers.

## When Not to Use

Order of wrappers matters and becomes confusing.

## In the Wild

- **Java**: `BufferedInputStream` wraps `FileInputStream`
- **Python**: `@decorator` syntax for functions
- **Express**: Middleware chain decorates request/response

## Run Examples

```bash
# Java
javac Decorator.java && java Decorator

# JavaScript
node Decorator.js

# TypeScript
npx tsx Decorator.ts

# C++
g++ -std=c++17 -o demo Decorator.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=02-structural/Decorator/Decorator.cs

# Go
go run Decorator.go

# Python
python3 Decorator.py
```

## Language Comparison

Python function decorators are syntactic sugar for this pattern.
