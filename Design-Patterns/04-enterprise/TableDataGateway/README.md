# Table Data Gateway Pattern

## Intent

An object that acts as a Gateway to a database table, holding CRUD SQL.

## Problem / Solution

**Problem:** Scattered SQL strings make schema changes risky.

**Solution:** One gateway class per table encapsulates all SQL for that table.

## Structure

```mermaid
classDiagram
    class Client
    class TableDataGateway
    Client --> TableDataGateway
```

## When to Use

Legacy procedural apps, Transaction Script companion, simple JDBC.

## When Not to Use

Rich domain models needing object graphs.

## Relation to GoF

Gateway pattern (POSA) applied to tables; lower-level than Repository.

## Trade-offs

Row-oriented not object-oriented; duplicates SQL across gateways.

## In the Wild

- **JDBC**: DAO/Table gateway classes
- **ADO.NET**: `SqlDataAdapter` patterns
- **Go database/sql**: Table-specific query structs

## Run Examples

```bash
# Java
javac TableDataGateway.java && java TableDataGateway

# JavaScript
node TableDataGateway.js

# TypeScript
npx tsx TableDataGateway.ts

# C++
g++ -std=c++17 -o demo TableDataGateway.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=04-enterprise/TableDataGateway/TableDataGateway.cs

# Go
go run TableDataGateway.go

# Python
python3 TableDataGateway.py
```

## Language Comparison

Precursor to Repository; still useful for reporting queries.
