# Active Record Pattern

## Intent

An object that wraps a database row and carries both data and access methods.

## Problem / Solution

**Problem:** Simple apps need fast CRUD without separate mapper layers.

**Solution:** Entity class includes `save()`, `find()`, `delete()` delegating to DB.

## Structure

```mermaid
classDiagram
    class Client
    class ActiveRecord
    Client --> ActiveRecord
```

## When to Use

Rails-style apps, prototypes, admin panels, simple CRUD.

## When Not to Use

Complex domain logic or multiple persistence stores.

## Relation to GoF

Opposite of Data Mapper; similar to combining domain + Gateway.

## Trade-offs

Tight DB coupling; hard to unit test; fat models.

## In the Wild

- **Ruby on Rails**: `ActiveRecord::Base`
- **Django**: `models.Model` with `.save()`
- **Laravel**: Eloquent ORM
- **SQLAlchemy**: Optional classical mapper mode

## Run Examples

```bash
# Java
javac ActiveRecord.java && java ActiveRecord

# JavaScript
node ActiveRecord.js

# TypeScript
npx tsx ActiveRecord.ts

# C++
g++ -std=c++17 -o demo ActiveRecord.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=04-enterprise/ActiveRecord/ActiveRecord.cs

# Go
go run ActiveRecord.go

# Python
python3 ActiveRecord.py
```

## Language Comparison

Ruby/Python ecosystems embrace AR; Java enterprise prefers Repository + Mapper.
