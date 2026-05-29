# Future Promise Pattern

## Intent

Represent a result that will be available asynchronously.

## Problem / Solution

**Problem:** Blocking threads while waiting for I/O wastes resources.

**Solution:** Future holds eventual value; Promise is the write side; compose with callbacks.

## Structure

```mermaid
classDiagram
    class Client
    class FuturePromise
    Client --> FuturePromise
```

## When to Use

Async I/O, parallel API calls, non-blocking UIs.

## When Not to Use

Simple sequential code where async adds complexity.

## Relation to GoF

Proxy for not-yet-available result; Command deferred execution.

## Trade-offs

Callback hell without async/await; error propagation.

## In the Wild

- **JavaScript**: `Promise`, `async/await`
- **Java**: `CompletableFuture`
- **C++**: `std::future`, `std::promise`
- **Python**: `asyncio.Future`

## Run Examples

```bash
# Java
javac FuturePromise.java && java FuturePromise

# JavaScript
node FuturePromise.js

# TypeScript
npx tsx FuturePromise.ts

# C++
g++ -std=c++17 -o demo FuturePromise.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=06-concurrency/FuturePromise/FuturePromise.cs

# Go
go run FuturePromise.go

# Python
python3 FuturePromise.py
```

## Language Comparison

async/await is syntactic sugar over promises in most languages.
