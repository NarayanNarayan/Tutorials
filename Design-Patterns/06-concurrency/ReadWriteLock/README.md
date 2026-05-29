# Read Write Lock Pattern

## Intent

Allow multiple concurrent readers or one exclusive writer.

## Problem / Solution

**Problem:** Mutex serializes all access even when readers do not conflict.

**Solution:** RW lock grants shared read locks and exclusive write locks.

## Structure

```mermaid
classDiagram
    class Client
    class ReadWriteLock
    Client --> ReadWriteLock
```

## When to Use

Read-heavy caches, config registries, in-memory indexes.

## When Not to Use

Write-heavy workloads where mutex is simpler.

## Relation to GoF

Specialized Mutex; Guarded Suspension for lock acquisition.

## Trade-offs

Writer starvation; implementation complexity; upgrade deadlocks.

## In the Wild

- **Java**: `ReentrantReadWriteLock`
- **C++**: `std::shared_mutex` (C++17)
- **Python**: `threading.RWLock` (third-party)
- **Go**: `sync.RWMutex`

## Run Examples

```bash
# Java
javac ReadWriteLock.java && java ReadWriteLock

# JavaScript
node ReadWriteLock.js

# TypeScript
npx tsx ReadWriteLock.ts

# C++
g++ -std=c++17 -o demo ReadWriteLock.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=06-concurrency/ReadWriteLock/ReadWriteLock.cs

# Go
go run ReadWriteLock.go

# Python
python3 ReadWriteLock.py
```

## Language Comparison

Go `RWMutex` is common for caches; prefer atomic/copy-on-write for simple cases.
