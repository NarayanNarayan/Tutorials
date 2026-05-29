# Chain of Responsibility Pattern

## Intent

Pass requests along a chain of handlers until one handles it.

## Problem / Solution

**Problem:** Sender should not know which object processes the request.

**Solution:** Each handler has `next`; processes or forwards.

## Structure

```mermaid
classDiagram
    class Client
    class ChainOfResponsibility
    Client --> ChainOfResponsibility
```

## When to Use

Middleware, servlet filters, event bubbling, approval workflows.

## When Not to Use

Exactly one handler must always run — use Strategy.

## In the Wild

- **Express/Koa**: Middleware pipeline
- **Java**: Servlet `FilterChain`
- **ASP.NET**: Middleware pipeline (`UseAuthentication`, etc.)

## Run Examples

```bash
# Java
javac ChainOfResponsibility.java && java ChainOfResponsibility

# JavaScript
node ChainOfResponsibility.js

# TypeScript
npx tsx ChainOfResponsibility.ts

# C++
g++ -std=c++17 -o demo ChainOfResponsibility.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=03-behavioral/ChainOfResponsibility/ChainOfResponsibility.cs

# Go
go run ChainOfResponsibility.go

# Python
python3 ChainOfResponsibility.py
```

## Language Comparison

Order in chain matters; document handler sequence.
