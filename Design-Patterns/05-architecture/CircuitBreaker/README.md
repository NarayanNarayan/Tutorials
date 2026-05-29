# Circuit Breaker Pattern

## Intent

Prevent cascading failures by stopping calls to failing dependencies.

## Problem / Solution

**Problem:** Retry storms and hung threads when downstream service is down.

**Solution:** Track failures; open circuit to fail fast; half-open probe for recovery.

## Structure

```mermaid
classDiagram
    class Client
    class CircuitBreaker
    Client --> CircuitBreaker
```

## When to Use

Microservice calls, external APIs, database connection pools.

## When Not to Use

In-process calls or when failures must always retry indefinitely.

## Relation to GoF

Proxy with failure policy; State pattern for open/half-open/closed.

## Trade-offs

Tuning thresholds; false opens; fallback logic complexity.

## In the Wild

- **Resilience4j**: Java circuit breaker
- **Polly**: .NET resilience policies
- **Hystrix**: Netflix (maintenance mode)
- **Opossum**: Node.js circuit breaker

## Run Examples

```bash
# Java
javac CircuitBreaker.java && java CircuitBreaker

# JavaScript
node CircuitBreaker.js

# TypeScript
npx tsx CircuitBreaker.ts

# C++
g++ -std=c++17 -o demo CircuitBreaker.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=05-architecture/CircuitBreaker/CircuitBreaker.cs

# Go
go run CircuitBreaker.go

# Python
python3 CircuitBreaker.py
```

## Language Comparison

Combine with retry and bulkhead for full resilience stack.
