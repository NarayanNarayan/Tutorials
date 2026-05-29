# Template Method Pattern

## Intent

Define skeleton of algorithm; subclasses override specific steps.

## Problem / Solution

**Problem:** Duplicate control flow with varying steps.

**Solution:** Base class defines template method calling abstract/hook steps.

## Structure

```mermaid
classDiagram
    class Client
    class TemplateMethod
    Client --> TemplateMethod
```

## When to Use

Export pipelines, test lifecycle, servlet processing.

## When Not to Use

All steps vary — use Strategy composition instead.

## In the Wild

- **JUnit**: `setUp` / `tearDown` hooks
- **Java**: `HttpServlet.service()` template
- **Django**: Class-based views with method overrides

## Run Examples

```bash
# Java
javac TemplateMethod.java && java TemplateMethod

# JavaScript
node TemplateMethod.js

# TypeScript
npx tsx TemplateMethod.ts

# C++
g++ -std=c++17 -o demo TemplateMethod.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=03-behavioral/TemplateMethod/TemplateMethod.cs

# Go
go run TemplateMethod.go

# Python
python3 TemplateMethod.py
```

## Language Comparison

Hollywood Principle: 'Don't call us, we'll call you.'
