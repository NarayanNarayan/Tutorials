# Bridge Pattern

## Intent

Decouple abstraction from implementation so both vary independently.

## Problem / Solution

**Problem:** Cartesian explosion of shape×renderer subclasses.

**Solution:** Abstraction holds implementation interface; concrete pairs compose freely.

## Structure

```mermaid
classDiagram
    class Client
    class Bridge
    Client --> Bridge
```

## When to Use

Cross-platform rendering, JDBC drivers, logging backends.

## When Not to Use

Only one implementation will ever exist.

## In the Wild

- **JDBC**: Connection abstraction + driver implementation
- **React Native**: JS bridge to native UI components
- **.NET**: Logging providers (`ILogger` + sinks)

## Run Examples

```bash
# Java
javac Bridge.java && java Bridge

# JavaScript
node Bridge.js

# TypeScript
npx tsx Bridge.ts

# C++
g++ -std=c++17 -o demo Bridge.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=02-structural/Bridge/Bridge.cs

# Go
go run Bridge.go

# Python
python3 Bridge.py
```

## Language Comparison

Bridge is planned upfront; Adapter retrofits incompatible interfaces.
