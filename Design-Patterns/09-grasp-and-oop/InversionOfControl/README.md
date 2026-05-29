# Inversion of Control Pattern

## Intent

Framework controls flow and calls application code via hooks/callbacks.

## Problem / Solution

**Problem:** Application code orchestrating framework leads to tight coupling.

**Solution:** Register plugins/handlers; framework invokes at lifecycle points.

## Structure

```mermaid
classDiagram
    class Client
    class InversionOfControl
    Client --> InversionOfControl
```

## When to Use

Web frameworks, test runners, plugin systems, event loops.

## When Not to Use

Simple scripts where you own the main loop.

## Relation to GoF

Hollywood Principle; Template Method at framework scale.

## Trade-offs

Learning framework lifecycle; debugging indirect control flow.

## In the Wild

- **Spring Boot**: Application runs inside Spring context
- **Express**: Middleware chain calls your handlers
- **JUnit**: Test runner invokes `@Test` methods

## Run Examples

```bash
# Java
javac InversionOfControl.java && java InversionOfControl

# JavaScript
node InversionOfControl.js

# TypeScript
npx tsx InversionOfControl.ts

# C++
g++ -std=c++17 -o demo InversionOfControl.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=09-grasp-and-oop/InversionOfControl/InversionOfControl.cs

# Go
go run InversionOfControl.go

# Python
python3 InversionOfControl.py
```

## Language Comparison

IoC container (DI) is one form; broader IoC includes event-driven callbacks.
