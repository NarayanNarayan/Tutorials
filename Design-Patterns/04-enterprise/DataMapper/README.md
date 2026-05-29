# Data Mapper Pattern

## Intent

Move data between domain objects and database while keeping them independent.

## Problem / Solution

**Problem:** Domain models should not know about tables, columns, or SQL.

**Solution:** Mapper classes translate between domain objects and persistence records.

## Structure

```mermaid
classDiagram
    class Client
    class DataMapper
    Client --> DataMapper
```

## When to Use

Rich domain models, multiple persistence schemas, legacy DB integration.

## When Not to Use

Anemic CRUD where domain equals DTO.

## Relation to GoF

Adapter between domain and DB; often used inside Repository.

## Trade-offs

Boilerplate mapping code; two representations to maintain.

## In the Wild

- **MyBatis**: SQL mappers separate from domain
- **Dapper**: Manual mapping in .NET
- **AutoMapper**: Convention-based object mapping
- **MapStruct**: Compile-time Java mappers

## Run Examples

```bash
# Java
javac DataMapper.java && java DataMapper

# JavaScript
node DataMapper.js

# TypeScript
npx tsx DataMapper.ts

# C++
g++ -std=c++17 -o demo DataMapper.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=04-enterprise/DataMapper/DataMapper.cs

# Go
go run DataMapper.go

# Python
python3 DataMapper.py
```

## Language Comparison

Contrast with Active Record where object knows persistence.
