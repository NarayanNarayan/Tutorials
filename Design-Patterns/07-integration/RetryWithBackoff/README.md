# Retry With Backoff Pattern

## Intent

Retry failed operations with increasing delays to avoid overwhelming systems.

## Problem / Solution

**Problem:** Immediate retries amplify outages (retry storms).

**Solution:** Exponential backoff with jitter; cap max retries; combine with circuit breaker.

## Structure

```mermaid
classDiagram
    class Client
    class RetryWithBackoff
    Client --> RetryWithBackoff
```

## When to Use

Network calls, transient DB errors, rate-limited APIs.

## When Not to Use

Non-idempotent operations without dedup.

## Relation to GoF

Strategy for retry policy; Chain of Responsibility for retry chain.

## Trade-offs

Increased latency; must distinguish transient vs permanent failures.

## In the Wild

- **Polly**: .NET retry policies
- **Resilience4j**: Retry module
- **AWS SDK**: Built-in retry with backoff
- **tenacity**: Python retry library

## Run Examples

```bash
# Java
javac RetryWithBackoff.java && java RetryWithBackoff

# JavaScript
node RetryWithBackoff.js

# TypeScript
npx tsx RetryWithBackoff.ts

# C++
g++ -std=c++17 -o demo RetryWithBackoff.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=07-integration/RetryWithBackoff/RetryWithBackoff.cs

# Go
go run RetryWithBackoff.go

# Python
python3 RetryWithBackoff.py
```

## Language Comparison

Exponential backoff + jitter is industry standard (AWS, Google APIs).
