# Container Presentational Pattern

## Intent

Split components into smart (data/logic) and dumb (render-only) parts.

## Problem / Solution

**Problem:** Components mixing fetch logic and markup are hard to reuse and test.

**Solution:** Container fetches and passes props; Presentational renders UI only.

## Structure

```mermaid
classDiagram
    class Client
    class ContainerPresentational
    Client --> ContainerPresentational
```

## When to Use

React/Vue component libraries, Storybook-driven UI development.

## When Not to Use

Hooks colocate logic cleanly without split files.

## Relation to GoF

Separation of concerns; Facade container hides data source.

## Trade-offs

Prop drilling; hooks reduced need for strict split.

## In the Wild

- **React**: Container/Presentational (legacy Dan Abramov post)
- **Storybook**: Test presentational components in isolation
- **React Query**: Data fetching replaces some container logic

## Run Examples

```bash
# Java
javac ContainerPresentational.java && java ContainerPresentational

# JavaScript
node ContainerPresentational.js

# TypeScript
npx tsx ContainerPresentational.ts

# C++
g++ -std=c++17 -o demo ContainerPresentational.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=08-frontend/ContainerPresentational/ContainerPresentational.cs

# Go
go run ContainerPresentational.go

# Python
python3 ContainerPresentational.py
```

## Language Comparison

Custom hooks often replace containers; presentational split still aids testing.
