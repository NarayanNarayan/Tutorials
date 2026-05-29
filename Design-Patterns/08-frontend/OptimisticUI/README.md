# Optimistic UI Pattern

## Intent

Update UI immediately assuming success; rollback on failure.

## Problem / Solution

**Problem:** Waiting for server response feels sluggish.

**Solution:** Apply change locally; send request; revert or reconcile on error.

## Structure

```mermaid
classDiagram
    class Client
    class OptimisticUI
    Client --> OptimisticUI
```

## When to Use

Likes, todos, drag-drop, chat messages.

## When Not to Use

Financial transactions requiring server confirmation first.

## Relation to GoF

Memento for rollback; Command with undo.

## Trade-offs

Conflict resolution; confusing rollback UX.

## In the Wild

- **React Query**: Optimistic updates via `onMutate`
- **Apollo Client**: Optimistic response
- **SWR**: Mutate with rollback

## Run Examples

```bash
# Java
javac OptimisticUI.java && java OptimisticUI

# JavaScript
node OptimisticUI.js

# TypeScript
npx tsx OptimisticUI.ts

# C++
g++ -std=c++17 -o demo OptimisticUI.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=08-frontend/OptimisticUI/OptimisticUI.cs

# Go
go run OptimisticUI.go

# Python
python3 OptimisticUI.py
```

## Language Comparison

Pair with idempotent APIs for safe retries after optimistic apply.
