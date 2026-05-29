# Mediator Pattern

## Intent

Define an object that encapsulates how a set of objects interact.

## Problem / Solution

**Problem:** Many-to-many object references create spaghetti dependencies.

**Solution:** Colleagues talk only through mediator.

## Structure

```mermaid
classDiagram
    class Client
    class Mediator
    Client --> Mediator
```

## When to Use

Chat rooms, air-traffic control, UI dialog coordination.

## When Not to Use

Few objects with simple relationships.

## In the Wild

- **Redux**: Store mediates state updates
- **.NET**: MediatR request/notification bus
- **Spring**: `ApplicationEventPublisher`

## Run Examples

```bash
# Java
javac Mediator.java && java Mediator

# JavaScript
node Mediator.js

# TypeScript
npx tsx Mediator.ts

# C++
g++ -std=c++17 -o demo Mediator.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=03-behavioral/Mediator/Mediator.cs

# Go
go run Mediator.go

# Python
python3 Mediator.py
```

## Language Comparison

Event buses are often mediator implementations.
