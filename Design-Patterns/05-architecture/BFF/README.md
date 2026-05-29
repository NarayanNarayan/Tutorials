# BFF Pattern

## Intent

Backend for Frontend — tailor API per client type (web, mobile, IoT).

## Problem / Solution

**Problem:** One generic API forces clients to over-fetch or under-fetch.

**Solution:** Dedicated backend per client experience aggregating microservices.

## Structure

```mermaid
classDiagram
    class Client
    class BFF
    Client --> BFF
```

## When to Use

Mobile vs web different data needs, GraphQL-like shaping without GraphQL.

## When Not to Use

Single client type with uniform API needs.

## Relation to GoF

Specialized Facade; Adapter shaping responses per client.

## Trade-offs

Duplication across BFFs; more services to deploy.

## In the Wild

- **Netflix Falcor**: Client-tailored data graph
- **GraphQL BFF**: Schema per client
- **Next.js API routes**: Web BFF layer

## Run Examples

```bash
# Java
javac BFF.java && java BFF

# JavaScript
node BFF.js

# TypeScript
npx tsx BFF.ts

# C++
g++ -std=c++17 -o demo BFF.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=05-architecture/BFF/BFF.cs

# Go
go run BFF.go

# Python
python3 BFF.py
```

## Language Comparison

BFF sits behind client; API Gateway sits in front of all services.
