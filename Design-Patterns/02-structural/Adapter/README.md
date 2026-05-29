# Adapter Pattern

## Intent

Convert one interface into another that clients expect.

## Problem / Solution

**Problem:** Legacy or third-party API does not match your interface.

**Solution:** Wrapper implements target interface; delegates to adaptee.

## Structure

```mermaid
classDiagram
    class Client
    class Adapter
    Client --> Adapter
```

## When to Use

Integrating legacy JSON APIs, stream wrappers, ORM adapters.

## When Not to Use

You control both interfaces — refactor instead.

## In the Wild

- **Java**: `InputStreamReader` adapts bytes → chars
- **Python**: `io.TextIOWrapper` adapts binary → text
- **Database**: ORM adapters mapping rows to domain objects

## Run Examples

```bash
# Java
javac Adapter.java && java Adapter

# JavaScript
node Adapter.js

# TypeScript
npx tsx Adapter.ts

# C++
g++ -std=c++17 -o demo Adapter.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=02-structural/Adapter/Adapter.cs

# Go
go run Adapter.go

# Python
python3 Adapter.py
```

## Language Comparison

Object adapter (composition) preferred over class adapter (inheritance).
