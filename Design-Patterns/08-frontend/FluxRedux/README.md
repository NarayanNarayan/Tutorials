# Flux Redux Pattern

## Intent

Unidirectional data flow: actions → reducer → new state → view.

## Problem / Solution

**Problem:** Two-way binding creates unpredictable state cascades in large apps.

**Solution:** Single store; pure reducers compute state; dispatch actions for all changes.

## Structure

```mermaid
classDiagram
    class Client
    class FluxRedux
    Client --> FluxRedux
```

## When to Use

Complex client state, time-travel debugging, predictable updates.

## When Not to Use

Simple local component state.

## Relation to GoF

Command (actions), State (reducer), Observer (store subscribers).

## Trade-offs

Boilerplate; async middleware needed (redux-thunk, saga).

## In the Wild

- **Redux**: Predictable state container
- **Zustand**: Simpler store
- **Pinia**: Vue store (Flux-like)
- **NgRx**: Angular Redux pattern

## Run Examples

```bash
# Java
javac FluxRedux.java && java FluxRedux

# JavaScript
node FluxRedux.js

# TypeScript
npx tsx FluxRedux.ts

# C++
g++ -std=c++17 -o demo FluxRedux.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=08-frontend/FluxRedux/FluxRedux.cs

# Go
go run FluxRedux.go

# Python
python3 FluxRedux.py
```

## Language Comparison

Redux Toolkit reduces boilerplate; Zustand for lighter apps.
