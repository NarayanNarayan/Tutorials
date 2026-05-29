# Claims Based Identity Pattern

## Intent

Represent identity and permissions as a set of claims rather than roles only.

## Problem / Solution

**Problem:** Role-only models are coarse and hard to federate across systems.

**Solution:** Token carries claims (sub, email, scopes); authorize by claim predicates.

## Structure

```mermaid
classDiagram
    class Client
    class ClaimsBasedIdentity
    Client --> ClaimsBasedIdentity
```

## When to Use

OAuth/OIDC, federated SSO, fine-grained authorization.

## When Not to Use

Single-app username/password with two roles.

## Relation to GoF

Decorator wrapping identity with claim set.

## Trade-offs

Token size; claim schema governance; revocation.

## In the Wild

- **OAuth 2.0 / OIDC**: Standard claims in JWT
- **ASP.NET Core**: ClaimsPrincipal
- **Keycloak**: Identity provider with claims mapping

## Run Examples

```bash
# Java
javac ClaimsBasedIdentity.java && java ClaimsBasedIdentity

# JavaScript
node ClaimsBasedIdentity.js

# TypeScript
npx tsx ClaimsBasedIdentity.ts

# C++
g++ -std=c++17 -o demo ClaimsBasedIdentity.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=10-security/ClaimsBasedIdentity/ClaimsBasedIdentity.cs

# Go
go run ClaimsBasedIdentity.go

# Python
python3 ClaimsBasedIdentity.py
```

## Language Comparison

RBAC (roles) vs ABAC (attributes/claims) — claims enable both.
