# Builder Pattern

## Intent

Separate construction of a complex object from its representation.

## Problem / Solution

**Problem:** Constructors with many optional parameters become unreadable.

**Solution:** Step-by-step builder accumulates parts; director optional.

## Structure

```mermaid
classDiagram
    class Client
    class Builder
    Client --> Builder
```

## When to Use

HTTP requests, SQL queries, config objects with many options.

## When Not to Use

Simple objects with few fields — use constructors or literals.

## In the Wild

- **Java**: Lombok `@Builder`, `StringBuilder`
- **Go**: Functional options: `NewServer(WithPort(8080))`
- **Python**: Pandas method chaining, `requests` session builder patterns
- **C#**: `StringBuilder`, FluentValidation rule builders

## Run Examples

```bash
# Java
javac Builder.java && java Builder

# JavaScript
node Builder.js

# TypeScript
npx tsx Builder.ts

# C++
g++ -std=c++17 -o demo Builder.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=01-creational/Builder/Builder.cs

# Go
go run Builder.go

# Python
python3 Builder.py
```

## Language Comparison

Go favors functional options over classic Builder classes.
