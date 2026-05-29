# Repository Pattern

## Intent

Mediate between domain and data mapping layers using a collection-like interface.

## Problem / Solution

**Problem:** Domain code becomes entangled with SQL, ORM APIs, and persistence details.

**Solution:** Define repository interfaces in the domain; concrete implementations handle persistence.

## Structure

```mermaid
classDiagram
    class Client
    class Repository
    Client --> Repository
```

## When to Use

DDD aggregates, testable domain logic, swapping storage backends.

## When Not to Use

Simple CRUD apps where Active Record is sufficient.

## Relation to GoF

Similar to Facade over data access; complements Data Mapper and Unit of Work.

## Trade-offs

Extra abstraction layer; mapping overhead; needs clear aggregate boundaries.

## In the Wild

- **Spring Data**: `JpaRepository<T, ID>` — derived queries
- **Django**: `Model.objects` is closer to Active Record; repos used in service layer
- **Entity Framework**: `IRepository<T>` community patterns
- **TypeORM**: Custom repository classes

## Run Examples

```bash
# Java
javac Repository.java && java Repository

# JavaScript
node Repository.js

# TypeScript
npx tsx Repository.ts

# C++
g++ -std=c++17 -o demo Repository.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=04-enterprise/Repository/Repository.cs

# Go
go run Repository.go

# Python
python3 Repository.py
```

## Language Comparison

Java/Spring favor explicit interfaces; Python often uses plain functions + protocols.
