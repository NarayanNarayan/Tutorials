# Proxy Pattern

## Intent

Provide a surrogate controlling access to another object.

## Problem / Solution

**Problem:** Expensive creation, remote access, or access control needed.

**Solution:** Proxy implements same interface; adds lazy load, caching, or security.

## Structure

```mermaid
classDiagram
    class Client
    class Proxy
    Client --> Proxy
```

## When to Use

Lazy loading ORM entities, virtual proxies, protection proxies.

## When Not to Use

Direct access is always cheap and safe.

## In the Wild

- **Java**: Dynamic proxies, Hibernate lazy associations
- **JavaScript**: `Proxy` built-in for meta-programming
- **C#**: `DispatchProxy`, Castle DynamicProxy

## Run Examples

```bash
# Java
javac Proxy.java && java Proxy

# JavaScript
node Proxy.js

# TypeScript
npx tsx Proxy.ts

# C++
g++ -std=c++17 -o demo Proxy.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=02-structural/Proxy/Proxy.cs

# Go
go run Proxy.go

# Python
python3 Proxy.py
```

## Language Comparison

JS `Proxy` is language-level; classic GoF proxy is a wrapper class.
