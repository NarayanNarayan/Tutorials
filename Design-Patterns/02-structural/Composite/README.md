# Composite Pattern

## Intent

Compose objects into tree structures; treat individual and groups uniformly.

## Problem / Solution

**Problem:** Client must distinguish files from folders inconsistently.

**Solution:** Component interface with leaf and composite implementations.

## Structure

```mermaid
classDiagram
    class Client
    class Composite
    Client --> Composite
```

## When to Use

File trees, UI component hierarchies, org charts.

## When Not to Use

Flat collections with no nesting.

## In the Wild

- **React**: Component trees — `<div><span/></div>`
- **Java**: Swing `JTree`, `Composite` in AWT
- **DOM**: Nodes — elements contain child elements

## Run Examples

```bash
# Java
javac Composite.java && java Composite

# JavaScript
node Composite.js

# TypeScript
npx tsx Composite.ts

# C++
g++ -std=c++17 -o demo Composite.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=02-structural/Composite/Composite.cs

# Go
go run Composite.go

# Python
python3 Composite.py
```

## Language Comparison

Composite enables recursive algorithms on entire subtrees.
