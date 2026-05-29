# Strategy Pattern

## Intent

Define family of algorithms, encapsulate each, make them interchangeable.

## Problem / Solution

**Problem:** Many related conditional branches for algorithm variants.

**Solution:** Context holds strategy interface; runtime selection of concrete strategy.

## Structure

```mermaid
classDiagram
    class Client
    class Strategy
    Client --> Strategy
```

## When to Use

Payment methods, sorting comparators, compression algorithms.

## When Not to Use

Only one algorithm ever used.

## In the Wild

- **Java**: `Comparator<T>`, `Collections.sort`
- **Python**: `sorted(items, key=...)`
- **C++**: Custom comparators for `std::sort`
- **Auth**: Pluggable password hash strategies (bcrypt, argon2)

## Run Examples

```bash
# Java
javac Strategy.java && java Strategy

# JavaScript
node Strategy.js

# TypeScript
npx tsx Strategy.ts

# C++
g++ -std=c++17 -o demo Strategy.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=03-behavioral/Strategy/Strategy.cs

# Go
go run Strategy.go

# Python
python3 Strategy.py
```

## Language Comparison

Strategy is composition; Template Method is inheritance-based variant.
