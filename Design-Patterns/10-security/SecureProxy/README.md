# Secure Proxy Pattern

## Intent

Control access to sensitive operations through an authorization-checking proxy.

## Problem / Solution

**Problem:** Direct object access bypasses security checks.

**Solution:** Proxy verifies credentials/roles before delegating to real subject.

## Structure

```mermaid
classDiagram
    class Client
    class SecureProxy
    Client --> SecureProxy
```

## When to Use

Protected resources, admin APIs, document access control.

## When Not to Use

Public read-only data with no auth requirements.

## Relation to GoF

GoF Protection Proxy; Decorator adds auth concern.

## Trade-offs

Performance of auth checks; proxy chain ordering.

## In the Wild

- **Spring Security**: Method security proxies
- **Java dynamic proxies**: AOP authorization
- **Envoy**: External auth proxy

## Run Examples

```bash
# Java
javac SecureProxy.java && java SecureProxy

# JavaScript
node SecureProxy.js

# TypeScript
npx tsx SecureProxy.ts

# C++
g++ -std=c++17 -o demo SecureProxy.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=10-security/SecureProxy/SecureProxy.cs

# Go
go run SecureProxy.go

# Python
python3 SecureProxy.py
```

## Language Comparison

Secure Proxy at object level; API gateway auth at network level.
