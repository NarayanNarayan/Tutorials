# Clean Architecture Pattern

## Intent

Dependency rule: source code dependencies point inward toward entities.

## Problem / Solution

**Problem:** Framework and DB details leak into business rules.

**Solution:** Entities → Use Cases → Interface Adapters → Frameworks; DTOs at boundaries.

## Structure

```mermaid
classDiagram
    class Client
    class CleanArchitecture
    Client --> CleanArchitecture
```

## When to Use

Long-lived systems, multiple delivery mechanisms (API, CLI, batch).

## When Not to Use

Short-lived MVPs where framework is the app.

## Relation to GoF

Hexagonal + Layered + DIP; Use Cases resemble Command pattern.

## Trade-offs

Ceremony and boilerplate; steep onboarding.

## In the Wild

- **Uncle Bob**: Original blog/book architecture
- **NestJS Clean**: Community templates
- **Android Clean**: Domain/data/presentation modules

## Run Examples

```bash
# Java
javac CleanArchitecture.java && java CleanArchitecture

# JavaScript
node CleanArchitecture.js

# TypeScript
npx tsx CleanArchitecture.ts

# C++
g++ -std=c++17 -o demo CleanArchitecture.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=05-architecture/CleanArchitecture/CleanArchitecture.cs

# Go
go run CleanArchitecture.go

# Python
python3 CleanArchitecture.py
```

## Language Comparison

Clean adds explicit use-case interactors; hexagonal emphasizes port naming.
