# Command Pattern

## Intent

Encapsulate a request as an object with execute/undo.

## Problem / Solution

**Problem:** Need queuing, logging, or undo for actions.

**Solution:** Command objects bind receiver + action; invoker triggers them.

## Structure

```mermaid
classDiagram
    class Client
    class Command
    Client --> Command
```

## When to Use

Undo/redo, job queues, macro recording, CQRS.

## When Not to Use

Simple callbacks suffice.

## In the Wild

- **Java Swing**: `Action` interface
- **CQRS**: Command handlers in MediatR, Axon
- **Android**: Menu/command pattern in UI toolkit

## Run Examples

```bash
# Java
javac Command.java && java Command

# JavaScript
node Command.js

# TypeScript
npx tsx Command.ts

# C++
g++ -std=c++17 -o demo Command.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=03-behavioral/Command/Command.cs

# Go
go run Command.go

# Python
python3 Command.py
```

## Language Comparison

Commands enable storing and replaying operations.
