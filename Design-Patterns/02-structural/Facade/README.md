# Facade Pattern

## Intent

Provide a unified high-level interface to a complex subsystem.

## Problem / Solution

**Problem:** Clients depend on many subsystem classes.

**Solution:** Facade delegates to subsystem; client uses one entry point.

## Structure

```mermaid
classDiagram
    class Client
    class Facade
    Client --> Facade
```

## When to Use

Checkout flows, library wrappers, API gateways.

## When Not to Use

Every client needs fine-grained subsystem control.

## In the Wild

- **Python**: `requests` hides sockets, SSL, encoding
- **Java**: SLF4J facade over Log4j/Logback
- **Frontend**: `axios` simplifies XMLHttpRequest/fetch

## Run Examples

```bash
# Java
javac Facade.java && java Facade

# JavaScript
node Facade.js

# TypeScript
npx tsx Facade.ts

# C++
g++ -std=c++17 -o demo Facade.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=02-structural/Facade/Facade.cs

# Go
go run Facade.go

# Python
python3 Facade.py
```

## Language Comparison

Facade reduces coupling; it does not add new behavior.
