# Singleton Pattern

## Intent

Ensure a class has only one instance and provide global access to it.

## Problem / Solution

**Problem:** Multiple instances of config/loggers cause inconsistent state.

**Solution:** Hide constructor; expose static accessor returning the sole instance.

## Structure

```mermaid
classDiagram
    class Client
    class Singleton
    Client --> Singleton
```

## When to Use

Shared resources: config, connection pools, loggers, caches.

## When Not to Use

Makes testing harder; prefer dependency injection in large apps.

## In the Wild

- **Java**: `Runtime.getRuntime()`, Spring `@Scope("singleton")`
- **Python**: `logging.getLogger()` module-level singleton
- **Go**: `sync.Once` for lazy initialization
- **Node.js**: Module cache — `require()` returns same instance
- **C#**: `Lazy<T>`, DI container singleton lifetime

## Run Examples

```bash
# Java
javac Singleton.java && java Singleton

# JavaScript
node Singleton.js

# TypeScript
npx tsx Singleton.ts

# C++
g++ -std=c++17 -o demo Singleton.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=01-creational/Singleton/Singleton.cs

# Go
go run Singleton.go

# Python
python3 Singleton.py
```

## Language Comparison

Go idiomatically uses package-level vars; Python uses modules as singletons.
