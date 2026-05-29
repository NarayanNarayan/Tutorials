# Lazy Load Pattern

## Intent

Delay loading of associated data until it is actually accessed.

## Problem / Solution

**Problem:** Eager loading entire object graphs wastes memory and I/O.

**Solution:** Proxy or placeholder loads related data on first access.

## Structure

```mermaid
classDiagram
    class Client
    class LazyLoad
    Client --> LazyLoad
```

## When to Use

ORM associations, large collections, UI lists with optional detail.

## When Not to Use

Batch jobs needing full graphs; N+1 query risk without fetch plans.

## Relation to GoF

Classic GoF Proxy for deferred loading.

## Trade-offs

N+1 queries; session must stay open; debugging is harder.

## In the Wild

- **Hibernate**: Lazy collections and proxies
- **Entity Framework**: `.Include()` vs lazy loading
- **SQLAlchemy**: `lazy='select'` relationship option

## Run Examples

```bash
# Java
javac LazyLoad.java && java LazyLoad

# JavaScript
node LazyLoad.js

# TypeScript
npx tsx LazyLoad.ts

# C++
g++ -std=c++17 -o demo LazyLoad.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=04-enterprise/LazyLoad/LazyLoad.cs

# Go
go run LazyLoad.go

# Python
python3 LazyLoad.py
```

## Language Comparison

Explicit eager loading (JOIN) vs lazy proxies is a key ORM trade-off.
