# Unit of Work Pattern

## Intent

Track changes to objects during a business transaction and commit atomically.

## Problem / Solution

**Problem:** Multiple repository writes must succeed or roll back together.

**Solution:** Unit of Work registers new/changed/deleted entities; commit flushes in one transaction.

## Structure

```mermaid
classDiagram
    class Client
    class UnitOfWork
    Client --> UnitOfWork
```

## When to Use

Multi-entity transactions, ORM session management, batch commits.

## When Not to Use

Single-table updates or event-only architectures with idempotent consumers.

## Relation to GoF

Works with Repository and Data Mapper; Memento-like snapshots for rollback.

## Trade-offs

Session lifetime complexity; stale entity bugs; harder in serverless.

## In the Wild

- **Hibernate**: `Session` as Unit of Work
- **Entity Framework**: `DbContext.SaveChanges()`
- **SQLAlchemy**: `session.commit()` tracks dirty objects
- **TypeORM**: `EntityManager` transaction scope

## Run Examples

```bash
# Java
javac UnitOfWork.java && java UnitOfWork

# JavaScript
node UnitOfWork.js

# TypeScript
npx tsx UnitOfWork.ts

# C++
g++ -std=c++17 -o demo UnitOfWork.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=04-enterprise/UnitOfWork/UnitOfWork.cs

# Go
go run UnitOfWork.go

# Python
python3 UnitOfWork.py
```

## Language Comparison

ORM sessions often implement UoW implicitly; explicit UoW helps non-ORM stacks.
