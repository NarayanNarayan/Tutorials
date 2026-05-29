# Active Object Pattern

## Intent

Method calls execute asynchronously on a dedicated thread via request queue.

## Problem / Solution

**Problem:** Client thread blocked by slow servant operations.

**Solution:** Proxy enqueues method requests; scheduler thread executes on servant.

## Structure

```mermaid
classDiagram
    class Client
    class ActiveObject
    Client --> ActiveObject
```

## When to Use

GUI threading, embedded systems, actor-like single-threaded servants.

## When Not to Use

When direct synchronous call is fast enough.

## Relation to GoF

Bridge between sync interface and async execution; precursor to Actor.

## Trade-offs

Queue backlog; ordering; return value handling via Future.

## In the Wild

- **Android Handler**: Message queue on Looper thread
- **CORBA**: Active Object pattern origin
- **Java Swing**: EDT for UI active object

## Run Examples

```bash
# Java
javac ActiveObject.java && java ActiveObject

# JavaScript
node ActiveObject.js

# TypeScript
npx tsx ActiveObject.ts

# C++
g++ -std=c++17 -o demo ActiveObject.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=11-posa/ActiveObject/ActiveObject.cs

# Go
go run ActiveObject.go

# Python
python3 ActiveObject.py
```

## Language Comparison

Active Object = one servant thread; Actor model generalizes to many.
