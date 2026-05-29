# Database Per Service Pattern

## Intent

Each microservice owns its private database; no direct cross-service DB access.

## Problem / Solution

**Problem:** Shared database couples services and prevents independent deployment.

**Solution:** Service-local schema; integrate via APIs or events only.

## Structure

```mermaid
classDiagram
    class Client
    class DatabasePerService
    Client --> DatabasePerService
```

## When to Use

Microservices, team autonomy, polyglot persistence.

## When Not to Use

Monolith or strong cross-service JOIN reporting needs.

## Relation to GoF

Encapsulation at data layer; Saga for cross-service consistency.

## Trade-offs

Distributed queries hard; data duplication; eventual consistency.

## In the Wild

- **Microservices patterns**: Chris Richardson
- **MongoDB + PostgreSQL**: Polyglot per service
- **Cassandra**: Per-service wide-column store

## Run Examples

```bash
# Java
javac DatabasePerService.java && java DatabasePerService

# JavaScript
node DatabasePerService.js

# TypeScript
npx tsx DatabasePerService.ts

# C++
g++ -std=c++17 -o demo DatabasePerService.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=07-integration/DatabasePerService/DatabasePerService.cs

# Go
go run DatabasePerService.go

# Python
python3 DatabasePerService.py
```

## Language Comparison

Shared DB antipattern is fastest start; split when teams/boundaries clear.
