# Actor Model Pattern

## Intent

Encapsulate state behind actors that communicate only via asynchronous messages.

## Problem / Solution

**Problem:** Shared mutable state with locks is hard to reason about.

**Solution:** Each actor has a mailbox; processes one message at a time; no shared state.

## Structure

```mermaid
classDiagram
    class Client
    class ActorModel
    Client --> ActorModel
```

## When to Use

Concurrent systems, distributed clusters, game servers, telecom.

## When Not to Use

Simple CRUD with low concurrency.

## Relation to GoF

Active Object; Mediator replaced by direct actor messaging.

## Trade-offs

Message ordering; debugging; serialization overhead distributed.

## In the Wild

- **Akka**: JVM/Scala actors
- **Erlang/OTP**: Original actor model
- **Orleans**: .NET virtual actors
- **Proto.Actor**: Go/C# actor framework

## Run Examples

```bash
# Java
javac ActorModel.java && java ActorModel

# JavaScript
node ActorModel.js

# TypeScript
npx tsx ActorModel.ts

# C++
g++ -std=c++17 -o demo ActorModel.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=06-concurrency/ActorModel/ActorModel.cs

# Go
go run ActorModel.go

# Python
python3 ActorModel.py
```

## Language Comparison

Actors vs threads: share nothing, message passing only.
