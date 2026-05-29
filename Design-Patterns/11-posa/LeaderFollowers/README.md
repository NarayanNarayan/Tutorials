# Leader Followers Pattern

## Intent

Leader thread accepts work; follower threads process it to reduce contention.

## Problem / Solution

**Problem:** All threads competing on accept() causes thundering herd.

**Solution:** Leader accepts connection then promotes follower to leader; processes on thread pool.

## Structure

```mermaid
classDiagram
    class Client
    class LeaderFollowers
    Client --> LeaderFollowers
```

## When to Use

High-concurrency accept loops, server thread pools.

## When Not to Use

Event loop architectures (Reactor) that multiplex differently.

## Relation to GoF

Thread Pool variant; Chain of Responsibility for leader promotion.

## Trade-offs

Complex handoff; platform-specific accept models.

## In the Wild

- **ACE framework**: Leader/Followers pattern implementation
- **Nginx**: Worker processes variant
- **Java NIO**: Boss/worker thread groups

## Run Examples

```bash
# Java
javac LeaderFollowers.java && java LeaderFollowers

# JavaScript
node LeaderFollowers.js

# TypeScript
npx tsx LeaderFollowers.ts

# C++
g++ -std=c++17 -o demo LeaderFollowers.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=11-posa/LeaderFollowers/LeaderFollowers.cs

# Go
go run LeaderFollowers.go

# Python
python3 LeaderFollowers.py
```

## Language Comparison

Similar to Half-Sync/Half-Async with explicit leader role for accept.
