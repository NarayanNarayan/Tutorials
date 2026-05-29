# Factory Method Pattern

## Intent

Define an interface for creating objects; let subclasses decide which class to instantiate.

## Problem / Solution

**Problem:** Client code should not depend on concrete product types.

**Solution:** Creator declares factory method; concrete creators return specific products.

## Structure

```mermaid
classDiagram
    class Client
    class FactoryMethod
    Client --> FactoryMethod
```

## When to Use

Framework hooks, plugin systems, transport/email/SMS selection.

## When Not to Use

Only one product type ever exists.

## In the Wild

- **Java**: `DocumentBuilderFactory.newInstance()`
- **React**: `React.createElement(type, props)`
- **Python**: SQLAlchemy session/engine factories
- **C++**: `std::make_unique<T>()` as simple factory

## Run Examples

```bash
# Java
javac FactoryMethod.java && java FactoryMethod

# JavaScript
node FactoryMethod.js

# TypeScript
npx tsx FactoryMethod.ts

# C++
g++ -std=c++17 -o demo FactoryMethod.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=01-creational/FactoryMethod/FactoryMethod.cs

# Go
go run FactoryMethod.go

# Python
python3 FactoryMethod.py
```

## Language Comparison

JavaScript often uses plain functions returning objects instead of class hierarchies.
