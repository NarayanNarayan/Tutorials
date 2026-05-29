# Dependency Injection Pattern

## Intent

Supply dependencies from outside rather than creating them inside a class.

## Problem / Solution

**Problem:** Hard-coded `new` dependencies hinder testing and swapping implementations.

**Solution:** Constructor/setter injection of interfaces; container wires graph.

## Structure

```mermaid
classDiagram
    class Client
    class DependencyInjection
    Client --> DependencyInjection
```

## When to Use

Enterprise apps, testability, plugin architectures.

## When Not to Use

Trivial scripts with one implementation.

## Relation to GoF

Inversion of Control; Factory for object graph assembly.

## Trade-offs

Container magic; runtime wiring errors; over-abstraction.

## In the Wild

- **Spring**: Autowired DI container
- **Dagger**: Compile-time Android DI
- **Inversify**: TypeScript DI
- **wire**: Go compile-time DI

## Run Examples

```bash
# Java
javac DependencyInjection.java && java DependencyInjection

# JavaScript
node DependencyInjection.js

# TypeScript
npx tsx DependencyInjection.ts

# C++
g++ -std=c++17 -o demo DependencyInjection.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=09-grasp-and-oop/DependencyInjection/DependencyInjection.cs

# Go
go run DependencyInjection.go

# Python
python3 DependencyInjection.py
```

## Language Comparison

Constructor injection preferred; service locator is anti-pattern variant.
