# Thread Pool Pattern

## Intent

Reuse a fixed set of worker threads to execute many short tasks.

## Problem / Solution

**Problem:** Thread creation per task is expensive and unbounded.

**Solution:** Submit tasks to pool queue; workers pull and execute.

## Structure

```mermaid
classDiagram
    class Client
    class ThreadPool
    Client --> ThreadPool
```

## When to Use

HTTP servers, batch processing, parallel I/O-bound work.

## When Not to Use

CPU-bound tasks exceeding core count without work stealing.

## Relation to GoF

Object Pool for threads; Command for task encapsulation.

## Trade-offs

Pool sizing; task queue growth; graceful shutdown.

## In the Wild

- **Java**: `ExecutorService`, `ForkJoinPool`
- **Python**: `concurrent.futures.ThreadPoolExecutor`
- **C++**: `std::async`, thread pools (BS::thread_pool)
- **Go**: Goroutine scheduler (implicit pool)

## Run Examples

```bash
# Java
javac ThreadPool.java && java ThreadPool

# JavaScript
node ThreadPool.js

# TypeScript
npx tsx ThreadPool.ts

# C++
g++ -std=c++17 -o demo ThreadPool.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=06-concurrency/ThreadPool/ThreadPool.cs

# Go
go run ThreadPool.go

# Python
python3 ThreadPool.py
```

## Language Comparison

Go goroutines avoid explicit pools; Java/C# use explicit executors.
