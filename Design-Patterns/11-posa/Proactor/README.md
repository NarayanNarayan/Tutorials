# Proactor Pattern

## Intent

Initiate async I/O and notify completion handlers when done.

## Problem / Solution

**Problem:** Reactor still ties up thread during I/O initiation on some platforms.

**Solution:** OS/async runtime completes I/O; proactor invokes completion handler.

## Structure

```mermaid
classDiagram
    class Client
    class Proactor
    Client --> Proactor
```

## When to Use

Windows IOCP, high-performance async servers, ASIO.

## When Not to Use

Simple blocking I/O apps.

## Relation to GoF

Future/Promise for I/O completion; Active Object variant.

## Trade-offs

Platform differences; harder to debug async chains.

## In the Wild

- **Boost.Asio**: Proactor-style async I/O
- **Windows IOCP**: Native proactor
- **io_uring**: Linux async I/O evolution

## Run Examples

```bash
# Java
javac Proactor.java && java Proactor

# JavaScript
node Proactor.js

# TypeScript
npx tsx Proactor.ts

# C++
g++ -std=c++17 -o demo Proactor.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=11-posa/Proactor/Proactor.cs

# Go
go run Proactor.go

# Python
python3 Proactor.py
```

## Language Comparison

Proactor decouples initiation from completion more than Reactor.
