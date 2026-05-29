# Service Layer Pattern

## Intent

Define an application's boundary and set of available operations as a layer of services.

## Problem / Solution

**Problem:** UI and domain logic mix transaction boundaries and use-case orchestration.

**Solution:** Service classes coordinate domain objects, repositories, and transactions.

## Structure

```mermaid
classDiagram
    class Client
    class ServiceLayer
    Client --> ServiceLayer
```

## When to Use

Use-case orchestration, transaction demarcation, API backends.

## When Not to Use

Thin serverless handlers that map 1:1 to single repository calls.

## Relation to GoF

Facade over domain + persistence; Command handlers in CQRS are related.

## Trade-offs

Can become god-services; anemic domain if all logic lives here.

## In the Wild

- **Spring**: `@Service` application services
- **NestJS**: Injectable service providers
- **ASP.NET**: Application service layer in Clean Architecture

## Run Examples

```bash
# Java
javac ServiceLayer.java && java ServiceLayer

# JavaScript
node ServiceLayer.js

# TypeScript
npx tsx ServiceLayer.ts

# C++
g++ -std=c++17 -o demo ServiceLayer.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=04-enterprise/ServiceLayer/ServiceLayer.cs

# Go
go run ServiceLayer.go

# Python
python3 ServiceLayer.py
```

## Language Comparison

Go often uses package-level service functions instead of classes.
