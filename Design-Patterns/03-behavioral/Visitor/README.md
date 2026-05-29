# Visitor Pattern

## Intent

Represent an operation on elements of an object structure without changing classes.

## Problem / Solution

**Problem:** New operations on stable class hierarchy without modifying nodes.

**Solution:** Double dispatch: nodes accept visitor; visitor defines per-type methods.

## Structure

```mermaid
classDiagram
    class Client
    class Visitor
    Client --> Visitor
```

## When to Use

AST traversal, compilers, lint rules, export serializers.

## When Not to Use

Hierarchy changes often — every new node updates all visitors.

## In the Wild

- **ESLint**: Rule visitors traverse AST nodes
- **Java**: `Files.walkFileTree` with `FileVisitor`
- **Compilers**: LLVM/Clang visitor passes

## Run Examples

```bash
# Java
javac Visitor.java && java Visitor

# JavaScript
node Visitor.js

# TypeScript
npx tsx Visitor.ts

# C++
g++ -std=c++17 -o demo Visitor.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=03-behavioral/Visitor/Visitor.cs

# Go
go run Visitor.go

# Python
python3 Visitor.py
```

## Language Comparison

Trade-off: easy new operations, hard new node types.
