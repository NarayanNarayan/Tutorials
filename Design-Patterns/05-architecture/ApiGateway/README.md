# Api Gateway Pattern

## Intent

Single entry point routing client requests to appropriate backend services.

## Problem / Solution

**Problem:** Clients coupling to many microservice endpoints and protocols.

**Solution:** Gateway handles routing, auth, rate limiting, protocol translation.

## Structure

```mermaid
classDiagram
    class Client
    class ApiGateway
    Client --> ApiGateway
```

## When to Use

Microservice frontends, mobile BFF alternative, API composition.

## When Not to Use

Single monolith API.

## Relation to GoF

Facade for distributed systems; Proxy with cross-cutting concerns.

## Trade-offs

Single point of failure; can become bloated 'god gateway'.

## In the Wild

- **Kong**: API gateway platform
- **AWS API Gateway**: Managed gateway
- **Spring Cloud Gateway**: Reactive routing
- **NGINX**: Reverse proxy gateway

## Run Examples

```bash
# Java
javac ApiGateway.java && java ApiGateway

# JavaScript
node ApiGateway.js

# TypeScript
npx tsx ApiGateway.ts

# C++
g++ -std=c++17 -o demo ApiGateway.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=05-architecture/ApiGateway/ApiGateway.cs

# Go
go run ApiGateway.go

# Python
python3 ApiGateway.py
```

## Language Comparison

Gateway for generic routing; BFF for client-specific aggregation.
