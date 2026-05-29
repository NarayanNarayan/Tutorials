# Strangler Fig Pattern

## Intent

Incrementally replace legacy system by routing traffic to new implementation.

## Problem / Solution

**Problem:** Big-bang rewrites fail and freeze feature development.

**Solution:** Facade routes increasing % of features to new system until legacy is retired.

## Structure

```mermaid
classDiagram
    class Client
    class StranglerFig
    Client --> StranglerFig
```

## When to Use

Monolith to microservices, framework migrations, cloud moves.

## When Not to Use

Small systems cheaper to rewrite outright.

## Relation to GoF

Facade + Proxy routing; gradual Adapter replacement.

## Trade-offs

Dual maintenance period; routing complexity; data sync.

## In the Wild

- **NGINX**: Traffic splitting by path/weight
- **Istio**: Canary routing weights
- **Feature flags**: LaunchDarkly for gradual cutover

## Run Examples

```bash
# Java
javac StranglerFig.java && java StranglerFig

# JavaScript
node StranglerFig.js

# TypeScript
npx tsx StranglerFig.ts

# C++
g++ -std=c++17 -o demo StranglerFig.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=07-integration/StranglerFig/StranglerFig.cs

# Go
go run StranglerFig.go

# Python
python3 StranglerFig.py
```

## Language Comparison

Named after strangler fig vines gradually replacing host tree.
