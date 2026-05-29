# Guarded Suspension Pattern

## Intent

Suspend execution until a condition becomes true, then proceed.

## Problem / Solution

**Problem:** Busy-waiting wastes CPU when waiting for buffer space or data.

**Solution:** Wait on condition variable/monitor until guard predicate holds.

## Structure

```mermaid
classDiagram
    class Client
    class GuardedSuspension
    Client --> GuardedSuspension
```

## When to Use

Producer-consumer buffers, connection pools, thread coordination.

## When Not to Use

Conditions met immediately — use simple lock.

## Relation to GoF

Monitor pattern; used inside Producer-Consumer.

## Trade-offs

Spurious wakeups; missed signals if used incorrectly.

## In the Wild

- **Java**: `wait()`/`notify()` on monitors
- **Python**: `threading.Condition`
- **C++**: `std::condition_variable`
- **Go**: Channels block until ready (idiomatic guarded suspension)

## Run Examples

```bash
# Java
javac GuardedSuspension.java && java GuardedSuspension

# JavaScript
node GuardedSuspension.js

# TypeScript
npx tsx GuardedSuspension.ts

# C++
g++ -std=c++17 -o demo GuardedSuspension.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=06-concurrency/GuardedSuspension/GuardedSuspension.cs

# Go
go run GuardedSuspension.go

# Python
python3 GuardedSuspension.py
```

## Language Comparison

Go channels encode guard + suspension without explicit condition vars.
