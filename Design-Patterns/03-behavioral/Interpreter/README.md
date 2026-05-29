# Interpreter Pattern

## Intent

Define grammar representation and an interpreter for sentences in the language.

## Problem / Solution

**Problem:** Need to evaluate simple domain-specific expressions.

**Solution:** Expression tree; each node interprets itself recursively.

## Structure

```mermaid
classDiagram
    class Client
    class Interpreter
    Client --> Interpreter
```

## When to Use

Simple DSLs, rule engines, template expressions.

## When Not to Use

Complex grammars — use parser generators.

## In the Wild

- **Regex**: Engines interpret pattern ASTs
- **SQL**: Parsers build AST then interpret/compile
- **CSS**: Selector engines

## Run Examples

```bash
# Java
javac Interpreter.java && java Interpreter

# JavaScript
node Interpreter.js

# TypeScript
npx tsx Interpreter.ts

# C++
g++ -std=c++17 -o demo Interpreter.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=03-behavioral/Interpreter/Interpreter.cs

# Go
go run Interpreter.go

# Python
python3 Interpreter.py
```

## Language Comparison

Keep grammars small; performance degrades on large trees.
