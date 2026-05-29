# Transaction Script Pattern

## Intent

Organize business logic as procedural scripts, one procedure per use case.

## Problem / Solution

**Problem:** Small apps do not justify full domain model investment.

**Solution:** Procedures orchestrate table gateways or repositories directly.

## Structure

```mermaid
classDiagram
    class Client
    class TransactionScript
    Client --> TransactionScript
```

## When to Use

Simple CRUD, reporting, migration scripts, MVPs.

## When Not to Use

Growing rule complexity — refactor to Domain Model.

## Relation to GoF

Procedural alternative to Service Layer + Domain Model.

## Trade-offs

Duplication as rules grow; harder to test isolated rules.

## In the Wild

- **Stored procedures**: DB-side transaction scripts
- **Rails controllers**: Fat controller anti-pattern variant
- **Shell scripts**: ETL and batch processing

## Run Examples

```bash
# Java
javac TransactionScript.java && java TransactionScript

# JavaScript
node TransactionScript.js

# TypeScript
npx tsx TransactionScript.ts

# C++
g++ -std=c++17 -o demo TransactionScript.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=04-enterprise/TransactionScript/TransactionScript.cs

# Go
go run TransactionScript.go

# Python
python3 TransactionScript.py
```

## Language Comparison

Fast to write; Fowler recommends upgrading path to Domain Model.
