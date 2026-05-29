# Secrets Vault Pattern

## Intent

Centralize secret storage, access control, rotation, and audit.

## Problem / Solution

**Problem:** Secrets in env files, code, and config repos leak in breaches.

**Solution:** Vault service with dynamic credentials, encryption, and access policies.

## Structure

```mermaid
classDiagram
    class Client
    class SecretsVault
    Client --> SecretsVault
```

## When to Use

Production deployments, CI/CD, multi-team secret sharing.

## When Not to Use

Local dev with dummy keys in .env (still avoid committing).

## Relation to GoF

Facade over secret backends; Proxy controls access.

## Trade-offs

Vault availability becomes critical dependency; ops overhead.

## In the Wild

- **HashiCorp Vault**: Industry-standard secrets vault
- **AWS Secrets Manager**: Cloud-managed secrets
- **Azure Key Vault**: Microsoft cloud vault
- **Kubernetes**: External Secrets Operator

## Run Examples

```bash
# Java
javac SecretsVault.java && java SecretsVault

# JavaScript
node SecretsVault.js

# TypeScript
npx tsx SecretsVault.ts

# C++
g++ -std=c++17 -o demo SecretsVault.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=10-security/SecretsVault/SecretsVault.cs

# Go
go run SecretsVault.go

# Python
python3 SecretsVault.py
```

## Language Comparison

Vault vs sealed secrets vs SSM Parameter Store — trade managed vs self-hosted.
